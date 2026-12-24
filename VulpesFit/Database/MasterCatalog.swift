import Foundation

enum MasterCatalog {
    static let ladders: [ExerciseLadder] = [
        ExerciseLadder(
            id: "horizontal_push",
            name: "Horizontal Push",
            targetMuscles: "Chest, Front Delts, Triceps",
            tiers: [
                "Wall push-up",
                "High incline push-up (counter/table)",
                "Low incline push-up (bench/chair)",
                "Standard floor push-up",
                "Diamond / close-grip push-up",
                "Decline push-up (feet elevated)",
                "Ring push-up (turn-out at top)",
                "Archer / typewriter push-up",
                "Pseudo-planche push-up (lean + protraction)",
                "Ring RTO pseudo-planche push-up / one-arm progression"
            ]
        ),
        ExerciseLadder(
            id: "vertical_push",
            name: "Vertical Push",
            targetMuscles: "Shoulders, Triceps, Upper Chest",
            tiers: [
                "Pike hold (feet on floor, hips high)",
                "Incline pike push-up",
                "Standard pike push-up",
                "Elevated pike push-up",
                "Support hold (bar or rings, locked elbows)",
                "Bench / foot-assisted dip",
                "Parallel bar / ring dip",
                "Ring RTO dip",
                "Chest-to-wall handstand hold",
                "Wall-assisted HSPU / strict ring HSPU"
            ]
        ),
        ExerciseLadder(
            id: "horizontal_pull",
            name: "Horizontal Pull",
            targetMuscles: "Mid/Lower Traps, Rhomboids, Rear Delts, Biceps",
            tiers: [
                "High-angle inverted row (bar or rings)",
                "Bent-knee inverted row",
                "Straight-body inverted row",
                "Feet-elevated inverted row",
                "Ring false-grip row",
                "Archer row (bar or rings)",
                "Tuck front-lever row",
                "Advanced tuck / one-leg front-lever row",
                "Straddle front-lever row",
                "Full front-lever row"
            ]
        ),
        ExerciseLadder(
            id: "vertical_pull",
            name: "Vertical Pull",
            targetMuscles: "Lats, Teres Major, Biceps, Brachialis",
            tiers: [
                "Dead hang + scapular pulls",
                "Band- or foot-assisted pull-up",
                "Eccentric (slow negative) pull-up",
                "Neutral-grip / chin-up (supinated)",
                "Strict pronated pull-up",
                "Ring pull-up with rotation",
                "Chest-to-bar pull-up",
                "L-sit pull-up",
                "Archer pull-up",
                "Weighted pull-up / strict muscle-up transition"
            ]
        ),
        ExerciseLadder(
            id: "knee_dominant",
            name: "Knee-Dominant Lower Body",
            targetMuscles: "Quads, Glutes",
            tiers: [
                "Sit-to-stand / box squat",
                "Bodyweight squat",
                "Reverse lunge (alternating)",
                "Bulgarian split squat",
                "Pause / tempo split squat",
                "Assisted pistol squat (ring/post)",
                "Skater squat",
                "Shrimp squat (rear-foot/hand-assisted)",
                "Full pistol squat",
                "Weighted / deficit pistol squat"
            ]
        ),
        ExerciseLadder(
            id: "hip_dominant",
            name: "Hip-Dominant Lower Body",
            targetMuscles: "Hamstrings, Glutes, Erectors",
            tiers: [
                "Glute bridge",
                "Hip-hinge / good morning",
                "Single-leg glute bridge",
                "Supported single-leg RDL",
                "Unassisted single-leg RDL",
                "Ring / slider hamstring curl (assisted)",
                "Nordic curl eccentric (controlled lower)",
                "Full Nordic hamstring curl",
                "Single-leg Nordic / elevated RDL",
                "Weighted single-leg RDL / dragon squat hybrid"
            ]
        ),
        ExerciseLadder(
            id: "anterior_core",
            name: "Anterior Core",
            targetMuscles: "Anterior Core & Anti-Extension",
            tiers: [
                "Dead bug (heel taps)",
                "Forearm plank",
                "Long-lever plank",
                "Hollow-body tuck hold",
                "Ring ab rollout (kneeling, short ROM)",
                "Hollow-body hold (straight legs)",
                "Hanging knee raises",
                "Ring ab rollout (standing/feet-elevated)",
                "Hanging leg raises / toes-to-bar",
                "L-sit (parallettes/rings) → V-sit progression"
            ]
        ),
        ExerciseLadder(
            id: "lateral_posterior_core",
            name: "Lateral & Posterior Core",
            targetMuscles: "Rotational, Lateral Trunk & Posterior Stability",
            tiers: [
                "Side plank (knees)",
                "Full side plank",
                "Copenhagen plank (short lever)",
                "Reverse hyperextension / Superman hold (floor)",
                "Side plank with hip dips / reach-through",
                "Ring fallout / anti-rotation press hold",
                "Hanging windshield-wiper tucks",
                "Back lever tuck hold (rings/bar)",
                "Hanging windshield wipers",
                "Advanced tuck / straddle back-lever hold"
            ]
        )
    ]

    private static let ladderMap: [String: ExerciseLadder] = Dictionary(
        uniqueKeysWithValues: ladders.map { ($0.id, $0) }
    )

    static func ladder(id: String) -> ExerciseLadder? {
        ladderMap[id]
    }

    static func ladderIds(for day: WorkoutDay) -> [String] {
        switch day {
        case .day1:
            return [
                "vertical_pull",
                "horizontal_push",
                "knee_dominant",
                "horizontal_pull",
                "hip_dominant",
                "anterior_core"
            ]
        case .day2:
            return [
                "vertical_push",
                "horizontal_pull",
                "hip_dominant",
                "horizontal_push",
                "knee_dominant",
                "lateral_posterior_core"
            ]
        case .day3:
            return [
                "horizontal_push",
                "vertical_pull",
                "knee_dominant",
                "vertical_push",
                "hip_dominant",
                "anterior_core"
            ]
        }
    }

    static func ladders(for day: WorkoutDay) -> [ExerciseLadder] {
        ladderIds(for: day).compactMap { ladder(id: $0) }
    }
}
