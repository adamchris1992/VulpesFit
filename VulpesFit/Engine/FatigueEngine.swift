import Foundation

struct FatigueEngine: Sendable {
    /// Decay time constant in hours (between 48 and 72 hours -> 60h exponential decay).
    static let decayTauHours: Double = 60.0
    static let lookbackDays: Double = 7.0

    /// Computes normalized residual fatigue [0.0, 1.0+] per muscle group over the trailing 7 days.
    static func residualFatigue(
        sessions: [WorkoutSession],
        exercises: [String: Exercise],
        referenceDate: Date = Date()
    ) -> [MuscleGroup: Double] {
        var rawFatigue: [MuscleGroup: Double] = Dictionary(
            uniqueKeysWithValues: MuscleGroup.allCases.map { ($0, 0.0) }
        )

        let cutoff = referenceDate.addingTimeInterval(-lookbackDays * 24.0 * 3600.0)

        for session in sessions {
            for set in session.sets where set.timestamp >= cutoff && set.timestamp <= referenceDate {
                guard let ex = exercises[set.exerciseId], !ex.isMobilityDrill else { continue }
                let hoursAgo = max(0.0, referenceDate.timeIntervalSince(set.timestamp) / 3600.0)
                let decay = exp(-hoursAgo / decayTauHours)
                let rpeFactor = Double(max(1, min(10, set.rpe))) / 10.0
                let setLoad = decay * rpeFactor * 0.14

                for (muscle, weight) in ex.primaryMuscles {
                    rawFatigue[muscle, default: 0.0] += setLoad * weight
                }
            }
        }

        return rawFatigue.mapValues { min(1.0, $0) }
    }

    static func averageFatigue(
        for exercise: Exercise,
        fatigueMap: [MuscleGroup: Double]
    ) -> Double {
        guard !exercise.primaryMuscles.isEmpty else { return 0.0 }
        let total = exercise.primaryMuscles.reduce(0.0) { acc, pair in
            acc + (fatigueMap[pair.key] ?? 0.0) * pair.value
        }
        let weightSum = exercise.primaryMuscles.values.reduce(0.0, +)
        return weightSum > 0 ? total / weightSum : 0.0
    }
}
