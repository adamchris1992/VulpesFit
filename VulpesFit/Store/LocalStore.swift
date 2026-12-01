import Foundation
import SwiftUI
import UIKit

@MainActor
@Observable
final class LocalStore {
    let stateURL: URL
    var state: AppState
    let ladders: [ExerciseLadder] = MasterCatalog.ladders

    // Active Workout Session State
    var activeWorkoutDay: WorkoutDay = .a
    var activeIncludeBonusLadders: Bool = false
    var activeSessionSets: [LoggedSet] = []
    var activeSessionStartedAt: Date?
    var activeSkillChecksPassed: Int = 0
    var activeSkillChecksFailed: Int = 0
    var isWorkoutPresented: Bool = false

    // Rest Timer
    var restRemainingSeconds: Int = 0
    var isResting: Bool = false
    private var restTask: Task<Void, Never>?

    static func defaultStateURL() throws -> URL {
        let appSupport = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let folder = appSupport.appendingPathComponent("VulpesFit", isDirectory: true)
        if !FileManager.default.fileExists(atPath: folder.path) {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        }
        return folder.appendingPathComponent("vulpesfit_state.json")
    }

    init(stateURL: URL? = nil) {
        let resolvedURL: URL
        if let stateURL {
            resolvedURL = stateURL
        } else {
            resolvedURL = (try? Self.defaultStateURL()) ?? FileManager.default.temporaryDirectory.appendingPathComponent("vulpesfit_state.json")
        }
        self.stateURL = resolvedURL
        self.state = Self.loadOrSeed(from: resolvedURL)
    }

    private static func loadOrSeed(from url: URL) -> AppState {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        if let data = try? Data(contentsOf: url),
           let decoded = try? decoder.decode(AppState.self, from: data) {
            return decoded
        }

        let now = Date()
        let initialProgress = Dictionary(uniqueKeysWithValues: MasterCatalog.ladders.map { ladder in
            (ladder.id, LadderProgress(
                ladderId: ladder.id,
                currentTier: 1,
                xp: 0,
                pendingSkillCheckTier: nil,
                bestPerformance: 0,
                calibratedInWeek1: false,
                lastUpdated: now
            ))
        })

        return AppState(
            currentWeekNumber: 1,
            nextWorkoutDay: .a,
            week1CompletedDays: [],
            ladderProgress: initialProgress,
            completedWorkouts: [],
            totalXP: 0
        )
    }

    func save() {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        if let data = try? encoder.encode(state) {
            try? data.write(to: stateURL, options: .atomic)
        }
    }

    func progress(for ladderId: String) -> LadderProgress {
        state.ladderProgress[ladderId] ?? LadderProgress(
            ladderId: ladderId,
            currentTier: 1,
            xp: 0,
            pendingSkillCheckTier: nil,
            bestPerformance: 0,
            calibratedInWeek1: false,
            lastUpdated: Date()
        )
    }

    func lastSessionPerformance(for ladderId: String, tier: Int) -> Int? {
        for workout in state.completedWorkouts.reversed() {
            let matching = workout.sets.filter { $0.ladderId == ladderId && $0.tier == tier }
            if let best = matching.map(\.value).max() {
                return best
            }
        }
        return nil
    }

    // MARK: - Workout Lifecycle

    func startWorkout(day: WorkoutDay? = nil, includeBonus: Bool = false) {
        activeWorkoutDay = day ?? state.nextWorkoutDay
        activeIncludeBonusLadders = includeBonus
        activeSessionSets = []
        activeSessionStartedAt = Date()
        activeSkillChecksPassed = 0
        activeSkillChecksFailed = 0
        isWorkoutPresented = true
    }

    func logSet(ladderId: String, value: Int, restSeconds: Int = 75) -> Bool {
        guard let ladder = MasterCatalog.ladder(id: ladderId) else { return false }
        var prog = progress(for: ladderId)

        let set = LoggedSet(
            id: UUID().uuidString,
            ladderId: ladderId,
            tier: prog.currentTier,
            value: value,
            timestamp: Date()
        )
        activeSessionSets.append(set)

        prog.xp += ProgressionLogic.setLoggedXP
        state.totalXP += ProgressionLogic.setLoggedXP

        let triggeredSkillCheck = ProgressionLogic.evaluateCheckpoint(
            progress: &prog,
            ladder: ladder,
            sessionSets: activeSessionSets
        )
        state.ladderProgress[ladderId] = prog
        save()

        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        startRestTimer(seconds: restSeconds)
        return triggeredSkillCheck
    }

    func submitWeek1Calibration(ladderId: String, rating: Week1CalibrationRating, loggedValue: Int) {
        guard let ladder = MasterCatalog.ladder(id: ladderId) else { return }
        var prog = progress(for: ladderId)
        ProgressionLogic.applyWeek1Placement(
            progress: &prog,
            ladder: ladder,
            rating: rating,
            loggedBest: loggedValue
        )
        state.ladderProgress[ladderId] = prog
        save()
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    func resolveSkillCheck(ladderId: String, passed: Bool, achievedValue: Int) {
        guard let ladder = MasterCatalog.ladder(id: ladderId) else { return }
        var prog = progress(for: ladderId)
        let xpEarned = ProgressionLogic.resolveSkillCheck(
            progress: &prog,
            ladder: ladder,
            passed: passed,
            achievedValue: achievedValue
        )
        state.ladderProgress[ladderId] = prog
        state.totalXP += xpEarned

        if passed {
            activeSkillChecksPassed += 1
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        } else {
            activeSkillChecksFailed += 1
            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        }
        save()
    }

    func setManualTier(ladderId: String, tier: Int) {
        guard let ladder = MasterCatalog.ladder(id: ladderId) else { return }
        var prog = progress(for: ladderId)
        prog.currentTier = max(1, min(ladder.steps.count, tier))
        prog.pendingSkillCheckTier = nil
        prog.lastUpdated = Date()
        state.ladderProgress[ladderId] = prog
        save()
    }

    func finishWorkout() {
        stopRestTimer()
        let end = Date()
        let duration = max(60, Int(end.timeIntervalSince(activeSessionStartedAt ?? end)))
        let wasWeek1 = state.isWeek1PlacementActive

        let completed = CompletedWorkout(
            id: UUID().uuidString,
            workoutDay: activeWorkoutDay,
            weekNumber: state.currentWeekNumber,
            isWeek1Placement: wasWeek1,
            completedAt: end,
            durationSeconds: duration,
            sets: activeSessionSets,
            skillChecksPassed: activeSkillChecksPassed,
            skillChecksFailed: activeSkillChecksFailed
        )
        state.completedWorkouts.append(completed)

        if state.currentWeekNumber == 1 {
            state.week1CompletedDays.insert(activeWorkoutDay)
        }

        // Advance A -> B -> C -> A (and increment week when wrapping C -> A)
        if activeWorkoutDay == .c {
            state.currentWeekNumber += 1
        }
        state.nextWorkoutDay = activeWorkoutDay.next

        save()
        isWorkoutPresented = false
    }

    func cancelWorkout() {
        stopRestTimer()
        isWorkoutPresented = false
    }

    // MARK: - Rest Timer

    func startRestTimer(seconds: Int) {
        restTask?.cancel()
        restRemainingSeconds = seconds
        isResting = true

        restTask = Task { [weak self] in
            while let self, !Task.isCancelled, self.restRemainingSeconds > 0 {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else { break }
                self.restRemainingSeconds = max(0, self.restRemainingSeconds - 1)
                if self.restRemainingSeconds == 0 {
                    self.isResting = false
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                }
            }
        }
    }

    func stopRestTimer() {
        restTask?.cancel()
        restTask = nil
        isResting = false
        restRemainingSeconds = 0
    }

    func adjustRestTimer(by delta: Int) {
        restRemainingSeconds = max(0, restRemainingSeconds + delta)
        if restRemainingSeconds == 0 {
            stopRestTimer()
        }
    }
}
