import Foundation
import SwiftUI
import UIKit

@MainActor
@Observable
final class AppStore {
    let database: SQLiteDatabase
    let healthKit = HealthKitManager()
    let liveActivity = RestTimerLiveActivityManager()

    var exercises: [Exercise] = []
    var edges: [ProgressionEdge] = []
    var profiles: [EquipmentProfile] = []
    var goals: [FitnessGoal] = []
    var nodeProgress: [String: UserNodeProgress] = [:]
    var sessions: [WorkoutSession] = []
    var hasCompletedOnboarding: Bool = false

    // Active Workout State
    var activeWorkout: PlannedWorkout?
    var currentSession: WorkoutSession?
    var isWorkoutPresented: Bool = false

    // Rest Timer State
    var restRemainingSeconds: Int = 0
    var restTotalSeconds: Int = 0
    var isResting: Bool = false
    private var restTimerTask: Task<Void, Never>?

    var statusBanner: String?

    init(database: SQLiteDatabase? = nil) {
        if let database {
            self.database = database
        } else {
            do {
                self.database = try SQLiteDatabase()
            } catch {
                fatalError("Could not initialize local SQLite database: \(error)")
            }
        }
        reloadAll()
    }

    func reloadAll() {
        exercises = (try? database.fetchExercises()) ?? SeedCatalog.exercises
        edges = (try? database.fetchEdges()) ?? SeedCatalog.edges
        profiles = (try? database.fetchEquipmentProfiles()) ?? [.livingRoomDefault, .bedroomDefault]
        goals = (try? database.fetchGoals()) ?? SeedCatalog.defaultGoals()
        let progressList = (try? database.fetchNodeProgress()) ?? []
        nodeProgress = Dictionary(uniqueKeysWithValues: progressList.map { ($0.exerciseId, $0) })
        sessions = (try? database.fetchWorkoutSessions()) ?? []
        hasCompletedOnboarding = database.hasCompletedOnboarding
    }

    var activeProfile: EquipmentProfile {
        profiles.first(where: \.isActive) ?? profiles.first ?? .livingRoomDefault
    }

    var activeGoal: FitnessGoal? {
        goals.first(where: \.isActive) ?? goals.first
    }

    var activeGoalRoadmap: [Exercise] {
        guard let goal = activeGoal else { return [] }
        return Pathfinder.roadmapForGoal(
            goal,
            exercises: exercises,
            edges: edges,
            progress: nodeProgress,
            equipment: activeProfile.availableEquipment
        )
    }

    var todayPlan: PlannedWorkout {
        SessionGenerator.generateSession(
            exercises: exercises,
            edges: edges,
            profile: activeProfile,
            activeGoal: activeGoal,
            progress: nodeProgress,
            recentSessions: sessions
        )
    }

    var muscleFatigue: [MuscleGroup: Double] {
        let map = Dictionary(uniqueKeysWithValues: exercises.map { ($0.id, $0) })
        return FatigueEngine.residualFatigue(sessions: sessions, exercises: map)
    }

    // MARK: - Profile & Goal Management

    func selectProfile(_ profile: EquipmentProfile) {
        var updated = profile
        updated.isActive = true
        try? database.saveEquipmentProfile(updated)
        reloadAll()
    }

    func saveProfile(_ profile: EquipmentProfile) {
        try? database.saveEquipmentProfile(profile)
        reloadAll()
    }

    func selectGoal(_ goal: FitnessGoal) {
        var updated = goal
        updated.isActive = true
        try? database.saveGoal(updated)
        reloadAll()
    }

    func createGoal(title: String, targetExercise: Exercise, targetReps: Int, targetWeightLbs: Double) {
        let goal = FitnessGoal(
            id: "goal_\(UUID().uuidString.prefix(8))",
            title: title,
            targetExerciseId: targetExercise.id,
            targetReps: targetReps,
            targetWeightLbs: targetWeightLbs,
            isActive: true,
            isCompleted: false,
            createdAt: Date()
        )
        try? database.saveGoal(goal)
        reloadAll()
    }

    func deleteGoal(_ goal: FitnessGoal) {
        try? database.deleteGoal(id: goal.id)
        reloadAll()
    }

    // MARK: - Onboarding Calibration

    func completeCalibration(unlockedExerciseIds: Set<String>) {
        let now = Date()
        for exId in unlockedExerciseIds {
            var current = nodeProgress[exId] ?? UserNodeProgress(
                exerciseId: exId,
                isUnlocked: true,
                isMastered: false,
                bestReps: 0,
                bestWeightLbs: 0,
                unlockedAt: now,
                masteredAt: nil
            )
            current.isUnlocked = true
            if current.unlockedAt == nil { current.unlockedAt = now }
            try? database.saveNodeProgress(current)
        }
        database.hasCompletedOnboarding = true
        reloadAll()
    }

    // MARK: - Active Workout

    func startTodayWorkout() {
        let plan = todayPlan
        activeWorkout = plan
        currentSession = WorkoutSession(
            id: UUID().uuidString,
            startedAt: Date(),
            completedAt: nil,
            durationSeconds: 0,
            focusPatterns: plan.focusPatterns,
            estimatedCalories: 0,
            notes: plan.title,
            sets: []
        )
        isWorkoutPresented = true
    }

    func logSet(for exercise: Exercise, reps: Int, weightLbs: Double, rpe: Int, restSeconds: Int) -> ProgressionOutcome? {
        guard var session = currentSession else { return nil }
        let existingCount = session.sets.filter { $0.exerciseId == exercise.id }.count
        let newSet = LoggedSet(
            id: UUID().uuidString,
            sessionId: session.id,
            exerciseId: exercise.id,
            setNumber: existingCount + 1,
            reps: reps,
            weightLbs: weightLbs,
            rpe: rpe,
            timestamp: Date()
        )
        session.sets.append(newSet)
        currentSession = session

        // Update best reps/weight
        var prog = nodeProgress[exercise.id] ?? UserNodeProgress(
            exerciseId: exercise.id,
            isUnlocked: true,
            isMastered: false,
            bestReps: reps,
            bestWeightLbs: weightLbs,
            unlockedAt: Date(),
            masteredAt: nil
        )
        prog.isUnlocked = true
        prog.bestReps = max(prog.bestReps, reps)
        prog.bestWeightLbs = max(prog.bestWeightLbs, weightLbs)
        try? database.saveNodeProgress(prog)
        nodeProgress[exercise.id] = prog

        // Check Auto-Progression
        let outcome = ProgressionEngine.evaluateMastery(
            for: exercise,
            sets: session.sets,
            allExercises: exercises,
            edges: edges,
            equipment: activeProfile.availableEquipment,
            currentProgress: nodeProgress
        )

        if let mastered = outcome.masteredExercise {
            var mProg = nodeProgress[mastered.id] ?? prog
            mProg.isMastered = true
            mProg.masteredAt = Date()
            try? database.saveNodeProgress(mProg)
            nodeProgress[mastered.id] = mProg

            for unlocked in outcome.newlyUnlockedExercises {
                let uProg = UserNodeProgress(
                    exerciseId: unlocked.id,
                    isUnlocked: true,
                    isMastered: false,
                    bestReps: 0,
                    bestWeightLbs: 0,
                    unlockedAt: Date(),
                    masteredAt: nil
                )
                try? database.saveNodeProgress(uProg)
                nodeProgress[unlocked.id] = uProg
            }

            if let goal = activeGoal, goal.targetExerciseId == mastered.id, reps >= goal.targetReps {
                var completedGoal = goal
                completedGoal.isCompleted = true
                try? database.saveGoal(completedGoal)
            }
        }

        // Haptic & Rest Timer
        let haptic = UIImpactFeedbackGenerator(style: .medium)
        haptic.impactOccurred()
        startRestTimer(seconds: restSeconds, exerciseName: exercise.name)

        return outcome
    }

    func finishWorkout() {
        stopRestTimer()
        guard var session = currentSession else {
            isWorkoutPresented = false
            return
        }
        let end = Date()
        session.completedAt = end
        session.durationSeconds = max(60, Int(end.timeIntervalSince(session.startedAt)))
        let totalReps = session.sets.reduce(0) { $0 + $1.reps }
        session.estimatedCalories = max(40.0, Double(session.durationSeconds) / 60.0 * 5.2 + Double(totalReps) * 0.35)

        try? database.saveWorkoutSession(session)
        let completedSession = session
        Task {
            await healthKit.logWorkout(completedSession)
        }

        currentSession = nil
        activeWorkout = nil
        isWorkoutPresented = false
        reloadAll()
    }

    func cancelWorkout() {
        stopRestTimer()
        currentSession = nil
        activeWorkout = nil
        isWorkoutPresented = false
    }

    // MARK: - Smart Rest Timer

    func startRestTimer(seconds: Int, exerciseName: String) {
        restTimerTask?.cancel()
        restTotalSeconds = seconds
        restRemainingSeconds = seconds
        isResting = true

        liveActivity.startOrUpdate(exerciseName: exerciseName, remainingSeconds: seconds)

        restTimerTask = Task { [weak self] in
            while let self, !Task.isCancelled, self.restRemainingSeconds > 0 {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else { break }
                self.restRemainingSeconds = max(0, self.restRemainingSeconds - 1)
                if self.restRemainingSeconds == 0 {
                    self.isResting = false
                    let notif = UINotificationFeedbackGenerator()
                    notif.notificationOccurred(.success)
                    self.liveActivity.end()
                }
            }
        }
    }

    func stopRestTimer() {
        restTimerTask?.cancel()
        restTimerTask = nil
        isResting = false
        restRemainingSeconds = 0
        liveActivity.end()
    }

    func adjustRestTimer(by delta: Int) {
        restRemainingSeconds = max(0, restRemainingSeconds + delta)
        if restRemainingSeconds == 0 {
            stopRestTimer()
        }
    }
}
