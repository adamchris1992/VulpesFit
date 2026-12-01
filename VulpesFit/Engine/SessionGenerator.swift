import Foundation

struct SessionGenerator: Sendable {
    /// Generates a deterministic 30–40 minute balanced beginner workout:
    /// 1. Dynamic Joint Prep (2-3 mobility drills)
    /// 2. Primary Goal Work (active roadmap node)
    /// 3. Antagonist Superset Pair (push/pull or squat/hinge balance)
    /// 4. Dumbbell / Household Accessory Finisher
    static func generateSession(
        exercises: [Exercise],
        edges: [ProgressionEdge],
        profile: EquipmentProfile,
        activeGoal: FitnessGoal?,
        progress: [String: UserNodeProgress],
        recentSessions: [WorkoutSession],
        referenceDate: Date = Date()
    ) -> PlannedWorkout {
        let exerciseMap = Dictionary(uniqueKeysWithValues: exercises.map { ($0.id, $0) })
        let fatigueMap = FatigueEngine.residualFatigue(
            sessions: recentSessions,
            exercises: exerciseMap,
            referenceDate: referenceDate
        )

        let availableMain = exercises.filter { !$0.isMobilityDrill && $0.isAvailable(with: profile.availableEquipment) }

        // 1. Primary Goal Work
        let primaryExercise: Exercise = pickPrimaryExercise(
            activeGoal: activeGoal,
            exercises: exercises,
            availableMain: availableMain,
            edges: edges,
            profile: profile,
            progress: progress,
            fatigueMap: fatigueMap
        )

        let primaryPattern = primaryExercise.movementPattern
        let antagonistPattern = primaryPattern.antagonist

        // 2. Antagonist Superset Pair
        let antagonistExercise = pickBestUnlockedOrStarter(
            pattern: antagonistPattern,
            excluding: [primaryExercise.id],
            availableMain: availableMain,
            progress: progress,
            fatigueMap: fatigueMap
        )

        // Secondary balance pattern (if upper body primary, pick squat/hinge; if lower, pick push/pull)
        let secondaryPattern: MovementPattern = {
            switch primaryPattern {
            case .horizontalPush, .horizontalPull, .verticalPush, .verticalPull:
                return .squat
            case .squat, .hinge:
                return .horizontalPush
            case .core:
                return .horizontalPull
            }
        }()

        let secondaryExercise = pickBestUnlockedOrStarter(
            pattern: secondaryPattern,
            excluding: [primaryExercise.id, antagonistExercise?.id].compactMap { $0 },
            availableMain: availableMain,
            progress: progress,
            fatigueMap: fatigueMap
        )

        // 3. Dumbbell / Household Accessory Finisher (Core or Hinge/Dumbbell)
        let finisherPattern: MovementPattern = primaryPattern == .core ? .hinge : .core
        let finisherExercise = pickBestUnlockedOrStarter(
            pattern: finisherPattern,
            excluding: [primaryExercise.id, antagonistExercise?.id, secondaryExercise?.id].compactMap { $0 },
            availableMain: availableMain,
            progress: progress,
            fatigueMap: fatigueMap
        )

        // 4. Dynamic Joint Prep (2-3 mobility drills matching today's patterns)
        let mobilityDrills = pickMobilityDrills(
            for: [primaryPattern, antagonistPattern, secondaryPattern],
            exercises: exercises,
            equipment: profile.availableEquipment
        )

        var blocks: [PlannedExerciseBlock] = []
        for drill in mobilityDrills {
            blocks.append(PlannedExerciseBlock(
                id: "prep_\(drill.id)",
                kind: .jointPrep,
                exercise: drill,
                targetSets: drill.masterySets,
                targetReps: drill.masteryReps,
                targetWeightLbs: 0,
                restSeconds: 30,
                supersetPairName: nil
            ))
        }

        let primaryLoad = suggestedLoad(for: primaryExercise, profile: profile)
        blocks.append(PlannedExerciseBlock(
            id: "primary_\(primaryExercise.id)",
            kind: .primaryGoal,
            exercise: primaryExercise,
            targetSets: primaryExercise.masterySets,
            targetReps: primaryExercise.masteryReps,
            targetWeightLbs: primaryLoad,
            restSeconds: 90,
            supersetPairName: nil
        ))

        if let antag = antagonistExercise {
            blocks.append(PlannedExerciseBlock(
                id: "antag_a_\(antag.id)",
                kind: .antagonistSuperset,
                exercise: antag,
                targetSets: 3,
                targetReps: antag.masteryReps,
                targetWeightLbs: suggestedLoad(for: antag, profile: profile),
                restSeconds: 60,
                supersetPairName: secondaryExercise?.name
            ))
        }

        if let sec = secondaryExercise {
            blocks.append(PlannedExerciseBlock(
                id: "antag_b_\(sec.id)",
                kind: .antagonistSuperset,
                exercise: sec,
                targetSets: 3,
                targetReps: sec.masteryReps,
                targetWeightLbs: suggestedLoad(for: sec, profile: profile),
                restSeconds: 75,
                supersetPairName: antagonistExercise?.name
            ))
        }

        if let fin = finisherExercise {
            blocks.append(PlannedExerciseBlock(
                id: "finisher_\(fin.id)",
                kind: .accessoryFinisher,
                exercise: fin,
                targetSets: 2,
                targetReps: fin.masteryReps,
                targetWeightLbs: suggestedLoad(for: fin, profile: profile),
                restSeconds: 60,
                supersetPairName: nil
            ))
        }

        let focusPatterns = Array(Set([primaryPattern, antagonistPattern, secondaryPattern]))
        let title = activeGoal.map { "Goal: \($0.title)" } ?? "\(primaryPattern.shortName) & \(antagonistPattern.shortName) Session"

        return PlannedWorkout(
            id: UUID().uuidString,
            title: title,
            estimatedMinutes: 35,
            blocks: blocks,
            focusPatterns: focusPatterns
        )
    }

    private static func pickPrimaryExercise(
        activeGoal: FitnessGoal?,
        exercises: [Exercise],
        availableMain: [Exercise],
        edges: [ProgressionEdge],
        profile: EquipmentProfile,
        progress: [String: UserNodeProgress],
        fatigueMap: [MuscleGroup: Double]
    ) -> Exercise {
        if let goal = activeGoal {
            let roadmap = Pathfinder.roadmapForGoal(
                goal,
                exercises: exercises,
                edges: edges,
                progress: progress,
                equipment: profile.availableEquipment
            )
            // Pick the highest unlocked (not yet mastered) node on the roadmap, or the first unmastered node
            if let activeNode = roadmap.first(where: { !(progress[$0.id]?.isMastered ?? false) && (progress[$0.id]?.isUnlocked ?? false) }) {
                return activeNode
            }
            if let firstUnlocked = roadmap.last(where: { progress[$0.id]?.isUnlocked ?? false }) {
                return firstUnlocked
            }
            if let firstRoadmap = roadmap.first {
                return firstRoadmap
            }
        }

        // Fallback: pick least-fatigued unlocked exercise
        let unlocked = availableMain.filter { progress[$0.id]?.isUnlocked ?? false }
        let pool = unlocked.isEmpty ? availableMain : unlocked
        return pool.min {
            FatigueEngine.averageFatigue(for: $0, fatigueMap: fatigueMap) <
            FatigueEngine.averageFatigue(for: $1, fatigueMap: fatigueMap)
        } ?? exercises[0]
    }

    private static func pickBestUnlockedOrStarter(
        pattern: MovementPattern,
        excluding: [String],
        availableMain: [Exercise],
        progress: [String: UserNodeProgress],
        fatigueMap: [MuscleGroup: Double]
    ) -> Exercise? {
        let candidates = availableMain.filter {
            $0.movementPattern == pattern && !excluding.contains($0.id)
        }
        let unlocked = candidates.filter { progress[$0.id]?.isUnlocked ?? false }
        if let bestUnlocked = unlocked.max(by: { $0.difficultyTier < $1.difficultyTier }) {
            return bestUnlocked
        }
        return candidates.min(by: {
            let f0 = FatigueEngine.averageFatigue(for: $0, fatigueMap: fatigueMap)
            let f1 = FatigueEngine.averageFatigue(for: $1, fatigueMap: fatigueMap)
            if abs(f0 - f1) > 0.15 { return f0 < f1 }
            return $0.difficultyTier < $1.difficultyTier
        })
    }

    private static func pickMobilityDrills(
        for patterns: [MovementPattern],
        exercises: [Exercise],
        equipment: Set<EquipmentItem>
    ) -> [Exercise] {
        let drills = exercises.filter { $0.isMobilityDrill && $0.isAvailable(with: equipment) }
        var picked: [Exercise] = []
        for pattern in patterns {
            if let match = drills.first(where: { $0.movementPattern == pattern && !picked.contains($0) }) {
                picked.append(match)
            }
        }
        for drill in drills where picked.count < 2 && !picked.contains(drill) {
            picked.append(drill)
        }
        return Array(picked.prefix(3))
    }

    private static func suggestedLoad(for exercise: Exercise, profile: EquipmentProfile) -> Double {
        if exercise.requiredEquipment.contains(.dumbbells) {
            return profile.dumbbellWeightsLbs.sorted().first ?? 15.0
        }
        if exercise.requiredEquipment.contains(.backpackLoaded) {
            return 10.0
        }
        return 0.0
    }
}
