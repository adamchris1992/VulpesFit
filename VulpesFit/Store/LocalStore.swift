import Foundation
import SwiftUI
import UIKit

@MainActor
@Observable
final class LocalStore {
    let stateURL: URL
    var state: AppState
    let ladders: [ExerciseLadder] = MasterCatalog.ladders

    // Lightweight check-offs for the current session only (not persisted as sets/reps)
    var checkedLadderIds: Set<String> = []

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
        return folder.appendingPathComponent("vulpesfit_v3_state.json")
    }

    init(stateURL: URL? = nil) {
        let resolvedURL: URL
        if let stateURL {
            resolvedURL = stateURL
        } else {
            resolvedURL = (try? Self.defaultStateURL())
                ?? FileManager.default.temporaryDirectory.appendingPathComponent("vulpesfit_v3_state.json")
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

        let initialTiers = Dictionary(
            uniqueKeysWithValues: MasterCatalog.ladders.map { ($0.id, 0) }
        )
        return AppState(
            weekNumber: 1,
            nextDay: .day1,
            currentTierByLadder: initialTiers,
            history: []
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

    func tierIndex(for ladderId: String) -> Int {
        guard let ladder = MasterCatalog.ladder(id: ladderId) else { return 0 }
        let raw = state.currentTierByLadder[ladderId] ?? 0
        return ladder.clampedIndex(raw)
    }

    func currentExercise(for ladder: ExerciseLadder) -> String {
        ladder.exerciseName(at: tierIndex(for: ladder.id))
    }

    func setTier(ladderId: String, index: Int) {
        guard let ladder = MasterCatalog.ladder(id: ladderId) else { return }
        state.currentTierByLadder[ladderId] = ladder.clampedIndex(index)
        save()
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    func toggleChecked(ladderId: String) {
        if checkedLadderIds.contains(ladderId) {
            checkedLadderIds.remove(ladderId)
        } else {
            checkedLadderIds.insert(ladderId)
        }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    func completeCurrentWorkout() {
        let day = state.nextDay
        let todaysLadders = MasterCatalog.ladders(for: day)
        let completedExercises = todaysLadders.map { ladder in
            let idx = tierIndex(for: ladder.id)
            return CompletedExercise(
                id: UUID().uuidString,
                ladderId: ladder.id,
                ladderName: ladder.name,
                tierIndex: idx,
                exerciseName: ladder.exerciseName(at: idx)
            )
        }

        let entry = CompletedWorkout(
            id: UUID().uuidString,
            day: day,
            weekNumber: state.weekNumber,
            completedAt: Date(),
            exercises: completedExercises
        )
        state.history.insert(entry, at: 0)

        if day == .day3 {
            state.weekNumber += 1
        }
        state.nextDay = day.next
        checkedLadderIds.removeAll()
        save()

        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    func deleteHistoryEntry(id: String) {
        state.history.removeAll { $0.id == id }
        save()
    }
}
