import Foundation

struct WeeklyStatsSummary: Sendable {
    let weekNumber: Int
    let totalReps: Int
    let totalHoldSeconds: Int
    let workoutsCompleted: Int
    let skillChecksPassed: Int
}

struct MuscleBalanceEntry: Identifiable, Sendable {
    var id: String { muscleGroup.rawValue }
    let muscleGroup: MuscleGroup
    let setsLogged: Int
}

struct StatsCalculator: Sendable {
    static func summary(forWeek week: Int, state: AppState, ladders: [ExerciseLadder]) -> WeeklyStatsSummary {
        let ladderMap = Dictionary(uniqueKeysWithValues: ladders.map { ($0.id, $0) })
        let workouts = state.completedWorkouts.filter { $0.weekNumber == week }

        var reps = 0
        var seconds = 0
        var passed = 0

        for workout in workouts {
            passed += workout.skillChecksPassed
            for set in workout.sets {
                guard let ladder = ladderMap[set.ladderId] else { continue }
                let step = ladder.step(forTier: set.tier)
                switch step.trackingType {
                case .reps: reps += set.value
                case .seconds: seconds += set.value
                }
            }
        }

        return WeeklyStatsSummary(
            weekNumber: week,
            totalReps: reps,
            totalHoldSeconds: seconds,
            workoutsCompleted: workouts.count,
            skillChecksPassed: passed
        )
    }

    static func effectiveStrengthScore(state: AppState, ladders: [ExerciseLadder]) -> Int {
        ladders.reduce(0) { sum, ladder in
            sum + (state.ladderProgress[ladder.id]?.currentTier ?? 1)
        }
    }

    static func weeklyMuscleBalance(week: Int, state: AppState, ladders: [ExerciseLadder]) -> [MuscleBalanceEntry] {
        let ladderMap = Dictionary(uniqueKeysWithValues: ladders.map { ($0.id, $0) })
        let workouts = state.completedWorkouts.filter { $0.weekNumber == week }

        var counts: [MuscleGroup: Int] = Dictionary(uniqueKeysWithValues: MuscleGroup.allCases.map { ($0, 0) })
        for workout in workouts {
            for set in workout.sets {
                if let ladder = ladderMap[set.ladderId] {
                    counts[ladder.muscleGroup, default: 0] += 1
                }
            }
        }

        return MuscleGroup.allCases.map { group in
            MuscleBalanceEntry(muscleGroup: group, setsLogged: counts[group] ?? 0)
        }
    }

    static func currentStreakDays(workouts: [CompletedWorkout], referenceDate: Date = Date()) -> Int {
        let cal = Calendar.current
        let days = Set(workouts.map { cal.startOfDay(for: $0.completedAt) })
        var streak = 0
        var cursor = cal.startOfDay(for: referenceDate)

        // Allow streak to continue if user hasn't worked out today yet, as long as yesterday is logged
        if !days.contains(cursor),
           let yesterday = cal.date(byAdding: .day, value: -1, to: cursor),
           days.contains(yesterday) {
            cursor = yesterday
        }

        while days.contains(cursor) {
            streak += 1
            guard let prev = cal.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = prev
        }
        return streak
    }
}
