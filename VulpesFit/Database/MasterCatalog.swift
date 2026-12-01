import Foundation

enum MasterCatalog {
    static let ladders: [ExerciseLadder] = [
        // MARK: - Chest & Triceps (Horizontal Push)
        makeLadder(
            id: "standard_pushup",
            name: "Standard Push-Up Progression",
            muscleGroup: .chestTriceps,
            workoutDay: .a,
            items: [
                ("Wall Push-Up", .reps, 15, 3, "Wall"),
                ("Incline Push-Up (Counter)", .reps, 12, 3, "Counter / High Surface"),
                ("Incline Push-Up (Chair)", .reps, 12, 3, "Sturdy Chair"),
                ("Knee Push-Up", .reps, 12, 3, "Floor"),
                ("Negative (Eccentric) Push-Up", .reps, 8, 3, "Floor (3–5s lower)"),
                ("Full Push-Up", .reps, 12, 3, "Floor"),
                ("Decline Push-Up", .reps, 10, 3, "Feet on Chair"),
                ("Archer Push-Up", .reps, 8, 3, "Floor"),
                ("Typewriter Push-Up", .reps, 8, 3, "Floor"),
                ("Assisted One-Arm Push-Up", .reps, 6, 3, "Chair / Yoga Block"),
                ("Straddle One-Arm Push-Up", .reps, 5, 3, "Floor"),
                ("Full One-Arm Push-Up", .reps, 5, 3, "Floor")
            ]
        ),
        makeLadder(
            id: "narrow_pushup",
            name: "Narrow / Triceps Push-Up Progression",
            muscleGroup: .chestTriceps,
            workoutDay: .c,
            items: [
                ("Wall Diamond Push-Up", .reps, 15, 3, "Wall"),
                ("Incline Diamond Push-Up", .reps, 12, 3, "Hands on Chair"),
                ("Knee Diamond Push-Up", .reps, 12, 3, "Floor"),
                ("Full Diamond (Close-Grip) Push-Up", .reps, 10, 3, "Floor"),
                ("Sphinx Push-Up", .reps, 10, 3, "Floor"),
                ("Bodyweight Triceps Extension", .reps, 10, 3, "Chair or Wall"),
                ("Floor Bodyweight Triceps Extension (Tiger Bend)", .reps, 8, 3, "Floor"),
                ("Pseudo Planche Push-Up", .reps, 8, 3, "Floor")
            ]
        ),
        makeLadder(
            id: "dip_progression",
            name: "Dip Progression",
            muscleGroup: .chestTriceps,
            workoutDay: .c,
            items: [
                ("Chair Dip (Knees Bent)", .reps, 12, 3, "Sturdy Chair"),
                ("Chair Dip (Legs Straight)", .reps, 12, 3, "Sturdy Chair"),
                ("Assisted Ring Dip (Feet on Ground)", .reps, 10, 3, "Gymnastics Rings"),
                ("Negative Ring Dip", .reps, 6, 3, "Gymnastics Rings"),
                ("Ring Dip", .reps, 8, 3, "Gymnastics Rings"),
                ("Bulgarian Ring Dip", .reps, 8, 3, "Gymnastics Rings")
            ]
        ),

        // MARK: - Shoulders & Triceps (Vertical Push)
        makeLadder(
            id: "pike_hspu",
            name: "Pike & Handstand Push-Up Progression",
            muscleGroup: .shouldersTriceps,
            workoutDay: .a,
            items: [
                ("Downward Dog Hold", .seconds, 30, 3, "Floor"),
                ("Pike Push-Up (Feet on Floor)", .reps, 10, 3, "Floor"),
                ("Elevated Pike Push-Up", .reps, 8, 3, "Feet on Chair"),
                ("Wall Walk", .reps, 4, 3, "Wall"),
                ("Chest-to-Wall Handstand Hold", .seconds, 30, 3, "Wall"),
                ("Negative Wall Handstand Push-Up", .reps, 5, 3, "Wall"),
                ("Wall Handstand Push-Up", .reps, 6, 3, "Wall"),
                ("Deficit Wall Handstand Push-Up", .reps, 5, 3, "Books / Chairs"),
                ("Freestanding Handstand Push-Up", .reps, 5, 3, "Floor"),
                ("90-Degree Push-Up", .reps, 3, 3, "Floor")
            ]
        ),

        // MARK: - Back & Biceps (Horizontal & Vertical Pull)
        makeLadder(
            id: "horizontal_pull",
            name: "Horizontal Pull (Row) Progression",
            muscleGroup: .backBiceps,
            workoutDay: .b,
            items: [
                ("Standing Doorframe / Towel Row", .reps, 15, 3, "Doorframe / Towel"),
                ("High Incline Ring Row", .reps, 12, 3, "Gymnastics Rings"),
                ("Medium Incline Ring Row (45°)", .reps, 12, 3, "Gymnastics Rings"),
                ("Horizontal Ring Row (Knees Bent)", .reps, 10, 3, "Gymnastics Rings"),
                ("Horizontal Ring Row (Legs Straight)", .reps, 10, 3, "Gymnastics Rings"),
                ("Feet-Elevated Ring Row", .reps, 10, 3, "Rings + Chair"),
                ("Archer Ring Row", .reps, 8, 3, "Gymnastics Rings"),
                ("Tuck Front Lever Row", .reps, 6, 3, "Bar or Rings"),
                ("Advanced Tuck Front Lever Row", .reps, 5, 3, "Bar or Rings"),
                ("One-Arm Ring Row", .reps, 5, 3, "Gymnastics Rings")
            ]
        ),
        makeLadder(
            id: "vertical_pull",
            name: "Vertical Pull (Pull-Up & Chin-Up) Progression",
            muscleGroup: .backBiceps,
            workoutDay: .b,
            items: [
                ("Dead Hang", .seconds, 30, 3, "Pull-Up Bar"),
                ("Scapular Pull-Up", .reps, 10, 3, "Pull-Up Bar"),
                ("Foot-Assisted Pull-Up", .reps, 10, 3, "Bar + Chair"),
                ("Negative (Eccentric) Chin-Up", .reps, 6, 3, "Pull-Up Bar"),
                ("Full Chin-Up (Supinated)", .reps, 8, 3, "Pull-Up Bar"),
                ("Negative (Eccentric) Pull-Up", .reps, 6, 3, "Pull-Up Bar"),
                ("Full Pull-Up (Pronated)", .reps, 8, 3, "Pull-Up Bar"),
                ("Wide-Grip Pull-Up", .reps, 8, 3, "Pull-Up Bar"),
                ("Chest-to-Bar Pull-Up", .reps, 6, 3, "Pull-Up Bar"),
                ("L-Sit Pull-Up", .reps, 6, 3, "Pull-Up Bar"),
                ("Archer Pull-Up", .reps, 6, 3, "Pull-Up Bar"),
                ("Typewriter Pull-Up", .reps, 6, 3, "Pull-Up Bar"),
                ("Assisted One-Arm Chin-Up / Pull-Up", .reps, 4, 3, "Bar / Strap / Ring"),
                ("Full One-Arm Chin-Up / Pull-Up", .reps, 3, 3, "Pull-Up Bar")
            ]
        ),

        // MARK: - Compound Upper Body (Pull + Push)
        makeLadder(
            id: "compound_muscleup",
            name: "Muscle-Up Progression",
            muscleGroup: .compoundUpper,
            workoutDay: .c,
            items: [
                ("Jumping Muscle-Up", .reps, 6, 3, "Bar or Rings"),
                ("Negative Muscle-Up", .reps, 5, 3, "Bar or Rings"),
                ("Kipping Bar Muscle-Up", .reps, 5, 3, "Pull-Up Bar"),
                ("Strict Bar Muscle-Up", .reps, 3, 3, "Pull-Up Bar"),
                ("Strict Ring Muscle-Up", .reps, 3, 3, "Gymnastics Rings")
            ]
        ),

        // MARK: - Quadriceps, Glutes & Hamstrings (Lower Body)
        makeLadder(
            id: "squat_progression",
            name: "Squat Progression",
            muscleGroup: .lowerBody,
            workoutDay: .a,
            items: [
                ("Chair-Assisted Squat (Sit-to-Stand)", .reps, 15, 3, "Sturdy Chair"),
                ("Chair Box Squat", .reps, 15, 3, "Sturdy Chair"),
                ("Bodyweight Squat (Air Squat)", .reps, 15, 3, "Floor"),
                ("Tempo / Pause Squat", .reps, 12, 3, "Floor"),
                ("Jump Squat", .reps, 12, 3, "Floor"),
                ("Bulgarian Split Squat", .reps, 10, 3, "Rear Foot on Chair"),
                ("Assisted Pistol Squat", .reps, 8, 3, "Doorframe / Chair"),
                ("Shrimp Squat (Beginner)", .reps, 8, 3, "Floor"),
                ("Rolling Pistol Squat", .reps, 8, 3, "Floor"),
                ("Full Pistol Squat", .reps, 6, 3, "Floor"),
                ("Elevated Shrimp Squat", .reps, 6, 3, "Thick Book / Step"),
                ("Dragon Squat", .reps, 5, 3, "Floor")
            ]
        ),
        makeLadder(
            id: "lunge_progression",
            name: "Lunge & Step Progression",
            muscleGroup: .lowerBody,
            workoutDay: .c,
            items: [
                ("Static Split Squat", .reps, 12, 3, "Floor"),
                ("Assisted Reverse Lunge", .reps, 12, 3, "Hand on Chair"),
                ("Reverse Lunge", .reps, 12, 3, "Floor"),
                ("Forward Lunge", .reps, 12, 3, "Floor"),
                ("Walking Lunge", .reps, 14, 3, "Floor"),
                ("Side Lunge (Assisted Cossack)", .reps, 10, 3, "Hands on Floor"),
                ("Full Cossack Squat", .reps, 10, 3, "Floor"),
                ("Jumping Lunge", .reps, 12, 3, "Floor")
            ]
        ),
        makeLadder(
            id: "hinge_progression",
            name: "Hinge & Posterior Chain Progression",
            muscleGroup: .lowerBody,
            workoutDay: .b,
            items: [
                ("Glute Bridge", .reps, 15, 3, "Floor"),
                ("Single-Leg Glute Bridge", .reps, 12, 3, "Floor"),
                ("Hip Thrust (Elevated)", .reps, 12, 3, "Chair / Couch"),
                ("Single-Leg Hip Thrust", .reps, 10, 3, "Chair / Couch"),
                ("Good Morning (Bodyweight)", .reps, 15, 3, "Floor"),
                ("Single-Leg Romanian Deadlift", .reps, 10, 3, "Floor"),
                ("Sliding Leg Curl", .reps, 10, 3, "Towel / Socks"),
                ("Single-Leg Sliding Leg Curl", .reps, 8, 3, "Towel / Socks"),
                ("Assisted Nordic Hamstring Curl", .reps, 6, 3, "Anchored Feet"),
                ("Negative Nordic Hamstring Curl", .reps, 5, 3, "Anchored Feet"),
                ("Full Nordic Hamstring Curl", .reps, 5, 3, "Anchored Feet")
            ]
        ),
        makeLadder(
            id: "calf_progression",
            name: "Calf Progression",
            muscleGroup: .lowerBody,
            workoutDay: .c,
            items: [
                ("Seated Calf Raise", .reps, 20, 3, "Sturdy Chair"),
                ("Standing Double-Leg Calf Raise (Floor)", .reps, 20, 3, "Floor"),
                ("Standing Double-Leg Calf Raise (Elevated)", .reps, 15, 3, "Stair / Thick Book"),
                ("Single-Leg Calf Raise (Floor)", .reps, 15, 3, "Floor"),
                ("Single-Leg Calf Raise (Elevated)", .reps, 15, 3, "Stair / Thick Book")
            ]
        ),

        // MARK: - Core & Midline
        makeLadder(
            id: "anti_extension",
            name: "Anti-Extension (Plank & Rollout) Progression",
            muscleGroup: .coreMidline,
            workoutDay: .a,
            items: [
                ("Incline Plank", .seconds, 30, 3, "Hands on Chair"),
                ("Knee Plank", .seconds, 30, 3, "Floor"),
                ("Forearm Plank", .seconds, 45, 3, "Floor"),
                ("High Plank", .seconds, 45, 3, "Floor"),
                ("RKC Plank", .seconds, 25, 3, "Floor"),
                ("Plank Shoulder Tap", .reps, 16, 3, "Floor"),
                ("Body Saw", .reps, 12, 3, "Floor"),
                ("Long-Lever Plank", .seconds, 30, 3, "Floor"),
                ("Knee Towel Rollout", .reps, 10, 3, "Towel on Smooth Floor"),
                ("Standing Towel Rollout", .reps, 8, 3, "Towel on Smooth Floor")
            ]
        ),
        makeLadder(
            id: "flexion_core",
            name: "Flexion (Leg Raise & Sit-Up) Progression",
            muscleGroup: .coreMidline,
            workoutDay: .c,
            items: [
                ("Dead Bug", .reps, 12, 3, "Floor"),
                ("Crunch", .reps, 15, 3, "Floor"),
                ("Reverse Crunch", .reps, 15, 3, "Floor"),
                ("Sit-Up", .reps, 15, 3, "Floor"),
                ("Lying Leg Raise (Knees Bent)", .reps, 12, 3, "Floor"),
                ("Lying Leg Raise (Legs Straight)", .reps, 12, 3, "Floor"),
                ("V-Up", .reps, 10, 3, "Floor"),
                ("Hanging Knee Raise", .reps, 10, 3, "Bar or Rings"),
                ("Hanging Straight-Leg Raise (90°)", .reps, 8, 3, "Bar or Rings"),
                ("Toes-to-Bar", .reps, 8, 3, "Pull-Up Bar"),
                ("Dragon Flag (Tuck)", .reps, 6, 3, "Chair Leg / Door"),
                ("Full Dragon Flag", .reps, 5, 3, "Chair Leg / Door")
            ]
        ),
        makeLadder(
            id: "isometric_compression",
            name: "Isometric Compression (L-Sit & V-Sit)",
            muscleGroup: .coreMidline,
            workoutDay: .a,
            items: [
                ("Foot-Supported L-Sit", .seconds, 25, 3, "Heels on Floor"),
                ("One-Leg Extended L-Sit", .seconds, 20, 3, "Floor / Chairs"),
                ("Tuck L-Sit", .seconds, 20, 3, "Floor or Two Chairs"),
                ("Advanced Tuck L-Sit", .seconds, 15, 3, "Floor or Two Chairs"),
                ("Full L-Sit", .seconds, 15, 3, "Floor or Two Chairs"),
                ("V-Sit", .seconds, 10, 3, "Floor"),
                ("Manna", .seconds, 5, 3, "Floor")
            ]
        ),
        makeLadder(
            id: "obliques_rotational",
            name: "Obliques & Rotational Core Progression",
            muscleGroup: .coreMidline,
            workoutDay: .b,
            items: [
                ("Side Plank (Knees Bent)", .seconds, 30, 3, "Floor"),
                ("Side Plank (Legs Straight)", .seconds, 30, 3, "Floor"),
                ("Side Plank with Hip Dip", .reps, 12, 3, "Floor"),
                ("Star Side Plank", .seconds, 20, 3, "Floor"),
                ("Russian Twist (Feet on Floor)", .reps, 16, 3, "Floor"),
                ("Russian Twist (Feet Elevated)", .reps, 16, 3, "Floor"),
                ("Floor Windshield Wiper (Knees Bent)", .reps, 12, 3, "Floor"),
                ("Floor Windshield Wiper (Legs Straight)", .reps, 10, 3, "Floor"),
                ("Hanging Windshield Wiper", .reps, 8, 3, "Pull-Up Bar")
            ]
        ),
        makeLadder(
            id: "lower_back_extension",
            name: "Lower Back & Spinal Extension Ladder",
            muscleGroup: .coreMidline,
            workoutDay: .c,
            items: [
                ("Bird-Dog", .reps, 12, 3, "Floor"),
                ("Prone Back Extension", .reps, 12, 3, "Floor"),
                ("Superman Hold / Raise", .seconds, 25, 3, "Floor"),
                ("Swimmer", .reps, 16, 3, "Floor"),
                ("Reverse Hyperextension", .reps, 12, 3, "Table or Counter"),
                ("Full Arch Body Hold", .seconds, 30, 3, "Floor")
            ]
        ),

        // MARK: - Full-Body & Isometric Static Holds
        makeLadder(
            id: "front_lever",
            name: "Front Lever Progression",
            muscleGroup: .isometricHolds,
            workoutDay: .b,
            items: [
                ("Tuck Front Lever", .seconds, 15, 3, "Bar or Rings"),
                ("Advanced Tuck Front Lever", .seconds, 12, 3, "Bar or Rings"),
                ("One-Leg Front Lever", .seconds, 10, 3, "Bar or Rings"),
                ("Straddle Front Lever", .seconds, 8, 3, "Bar or Rings"),
                ("Full Front Lever", .seconds, 5, 3, "Bar or Rings")
            ]
        ),
        makeLadder(
            id: "back_lever",
            name: "Back Lever Progression",
            muscleGroup: .isometricHolds,
            workoutDay: .c,
            items: [
                ("German Hang", .seconds, 20, 3, "Bar or Rings"),
                ("Skin the Cat", .reps, 5, 3, "Bar or Rings"),
                ("Tuck Back Lever", .seconds, 15, 3, "Bar or Rings"),
                ("Advanced Tuck Back Lever", .seconds, 12, 3, "Bar or Rings"),
                ("Straddle Back Lever", .seconds, 10, 3, "Bar or Rings"),
                ("Full Back Lever", .seconds, 6, 3, "Bar or Rings")
            ]
        ),
        makeLadder(
            id: "planche_progression",
            name: "Planche Progression",
            muscleGroup: .isometricHolds,
            workoutDay: .a,
            items: [
                ("Planche Lean", .seconds, 25, 3, "Floor or Rings"),
                ("Frog Stand (Crow Pose)", .seconds, 20, 3, "Floor"),
                ("Tuck Planche", .seconds, 15, 3, "Floor or Rings"),
                ("Advanced Tuck Planche", .seconds, 10, 3, "Floor or Rings"),
                ("Straddle Planche", .seconds, 8, 3, "Floor or Rings"),
                ("Full Planche", .seconds, 5, 3, "Floor or Rings")
            ]
        )
    ]

    static let coreLadderIdsByDay: [WorkoutDay: [String]] = [
        .a: ["standard_pushup", "pike_hspu", "squat_progression", "anti_extension"],
        .b: ["horizontal_pull", "vertical_pull", "hinge_progression", "obliques_rotational"],
        .c: ["dip_progression", "narrow_pushup", "lunge_progression", "flexion_core"]
    ]

    static func ladders(for day: WorkoutDay, includeBonus: Bool = false) -> [ExerciseLadder] {
        if includeBonus {
            return ladders.filter { $0.workoutDay == day }
        }
        let coreIds = coreLadderIdsByDay[day] ?? []
        return coreIds.compactMap { id in ladders.first(where: { $0.id == id }) }
    }

    static func ladder(id: String) -> ExerciseLadder? {
        ladders.first { $0.id == id }
    }

    private static func makeLadder(
        id: String,
        name: String,
        muscleGroup: MuscleGroup,
        workoutDay: WorkoutDay,
        items: [(String, TrackingType, Int, Int, String)]
    ) -> ExerciseLadder {
        let steps = items.enumerated().map { index, item in
            ExerciseStep(
                id: "\(id)_t\(index + 1)",
                ladderId: id,
                tier: index + 1,
                name: item.0,
                trackingType: item.1,
                checkpointTarget: item.2,
                targetSets: item.3,
                equipmentNote: item.4
            )
        }
        return ExerciseLadder(
            id: id,
            name: name,
            muscleGroup: muscleGroup,
            workoutDay: workoutDay,
            steps: steps
        )
    }
}
