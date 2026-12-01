import Foundation

struct ProgressionOutcome: Sendable {
    let masteredExercise: Exercise?
    let newlyUnlockedExercises: [Exercise]
}

struct ProgressionEngine: Sendable {
    /// Evaluates if sets logged for `exercise` meet mastery criteria (`masterySets × masteryReps` at `RPE <= masteryMaxRPE`),
    /// and returns any newly unlocked downstream nodes.
    static func evaluateMastery(
        for exercise: Exercise,
        sets: [LoggedSet],
        allExercises: [Exercise],
        edges: [ProgressionEdge],
        equipment: Set<EquipmentItem>,
        currentProgress: [String: UserNodeProgress]
    ) -> ProgressionOutcome {
        let qualifyingSets = sets.filter {
            $0.exerciseId == exercise.id &&
            $0.reps >= exercise.masteryReps &&
            $0.rpe <= exercise.masteryMaxRPE
        }

        guard qualifyingSets.count >= exercise.masterySets else {
            return ProgressionOutcome(masteredExercise: nil, newlyUnlockedExercises: [])
        }

        let exerciseMap = Dictionary(uniqueKeysWithValues: allExercises.map { ($0.id, $0) })
        let downstreamIds = edges
            .filter { $0.fromExerciseId == exercise.id }
            .map(\.toExerciseId)

        var unlocked: [Exercise] = []
        for nextId in downstreamIds {
            guard let nextEx = exerciseMap[nextId],
                  nextEx.isAvailable(with: equipment) else { continue }
            if !(currentProgress[nextId]?.isUnlocked ?? false) {
                unlocked.append(nextEx)
            }
        }

        return ProgressionOutcome(masteredExercise: exercise, newlyUnlockedExercises: unlocked)
    }

    /// Finds an immediate 1-tier regression exercise when RPE == 10 or reps fall short.
    static func regressionExercise(
        for exercise: Exercise,
        allExercises: [Exercise],
        edges: [ProgressionEdge],
        equipment: Set<EquipmentItem>
    ) -> Exercise? {
        let exerciseMap = Dictionary(uniqueKeysWithValues: allExercises.map { ($0.id, $0) })
        let incoming = edges
            .filter { $0.toExerciseId == exercise.id }
            .compactMap { exerciseMap[$0.fromExerciseId] }
            .filter { $0.isAvailable(with: equipment) }

        if let direct = incoming.max(by: { $0.difficultyTier < $1.difficultyTier }) {
            return direct
        }

        return allExercises
            .filter {
                $0.movementPattern == exercise.movementPattern &&
                !$0.isMobilityDrill &&
                $0.difficultyTier < exercise.difficultyTier &&
                $0.isAvailable(with: equipment)
            }
            .max(by: { $0.difficultyTier < $1.difficultyTier })
    }
}
