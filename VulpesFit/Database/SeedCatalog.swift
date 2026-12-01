import Foundation

enum SeedCatalog {
    static let exercises: [Exercise] = [
        // MARK: - Horizontal Push (7)
        Exercise(
            id: "wall_pushup",
            name: "Wall Push-Up",
            movementPattern: .horizontalPush,
            difficultyTier: 1.0,
            primaryMuscles: [.chest: 0.6, .frontDelts: 0.25, .triceps: 0.15],
            requiredEquipment: [.wall],
            masterySets: 3, masteryReps: 12, masteryMaxRPE: 7,
            cueMove: "Lean chest toward the wall with elbows tucked 45 degrees, then press back.",
            cueMistake: "Avoid flaring elbows out wide or shrugging shoulders toward ears.",
            startImageName: "wall_pushup_start", endImageName: "wall_pushup_end"
        ),
        Exercise(
            id: "counter_incline_pushup",
            name: "Counter Incline Push-Up",
            movementPattern: .horizontalPush,
            difficultyTier: 2.0,
            primaryMuscles: [.chest: 0.6, .frontDelts: 0.25, .triceps: 0.15],
            requiredEquipment: [.diningTable],
            masterySets: 3, masteryReps: 10, masteryMaxRPE: 7,
            cueMove: "Lower chest to the table edge over 2 seconds, then press back up.",
            cueMistake: "Keep hips straight—do not sag toward the counter.",
            startImageName: "counter_incline_pushup_start", endImageName: "counter_incline_pushup_end"
        ),
        Exercise(
            id: "chair_incline_pushup",
            name: "Chair Incline Push-Up",
            movementPattern: .horizontalPush,
            difficultyTier: 3.0,
            primaryMuscles: [.chest: 0.6, .frontDelts: 0.2, .triceps: 0.2],
            requiredEquipment: [.sturdyChair],
            masterySets: 3, masteryReps: 10, masteryMaxRPE: 7,
            cueMove: "Brace your core and lower your sternum between your hands on the chair.",
            cueMistake: "Make sure the chair is braced against a wall so it cannot slide.",
            startImageName: "chair_incline_pushup_start", endImageName: "chair_incline_pushup_end"
        ),
        Exercise(
            id: "db_floor_press",
            name: "Dumbbell Floor Press",
            movementPattern: .horizontalPush,
            difficultyTier: 3.5,
            primaryMuscles: [.chest: 0.55, .triceps: 0.25, .frontDelts: 0.2],
            requiredEquipment: [.dumbbells],
            masterySets: 3, masteryReps: 10, masteryMaxRPE: 7,
            cueMove: "Lower dumbbells until upper arms gently touch the floor, then press up.",
            cueMistake: "Do not bounce your elbows off the floor; pause briefly at the bottom.",
            startImageName: "db_floor_press_start", endImageName: "db_floor_press_end"
        ),
        Exercise(
            id: "knee_pushup",
            name: "Knee / Negative Push-Up",
            movementPattern: .horizontalPush,
            difficultyTier: 4.0,
            primaryMuscles: [.chest: 0.6, .triceps: 0.25, .frontDelts: 0.15],
            requiredEquipment: [.none],
            masterySets: 3, masteryReps: 10, masteryMaxRPE: 7,
            cueMove: "Keep a straight line from knees to head as you lower chest to the floor.",
            cueMistake: "Avoid bending at the hips so your butt stays up in the air.",
            startImageName: "knee_pushup_start", endImageName: "knee_pushup_end"
        ),
        Exercise(
            id: "full_pushup",
            name: "Strict Push-Up",
            movementPattern: .horizontalPush,
            difficultyTier: 5.0,
            primaryMuscles: [.chest: 0.6, .triceps: 0.25, .frontDelts: 0.15],
            requiredEquipment: [.none],
            masterySets: 3, masteryReps: 10, masteryMaxRPE: 7,
            cueMove: "Squeeze glutes and core, lower chest to an inch above the floor, and drive up.",
            cueMistake: "Do not let your lower back arch or head crane forward first.",
            startImageName: "full_pushup_start", endImageName: "full_pushup_end"
        ),
        Exercise(
            id: "diamond_pushup",
            name: "Close-Grip Push-Up",
            movementPattern: .horizontalPush,
            difficultyTier: 6.5,
            primaryMuscles: [.triceps: 0.45, .chest: 0.4, .frontDelts: 0.15],
            requiredEquipment: [.none],
            masterySets: 3, masteryReps: 10, masteryMaxRPE: 7,
            cueMove: "Place hands inside shoulder width and keep elbows grazing your ribs.",
            cueMistake: "Do not let elbows flare outward; keep wrists stacked comfortably.",
            startImageName: "diamond_pushup_start", endImageName: "diamond_pushup_end"
        ),

        // MARK: - Vertical Push (5)
        Exercise(
            id: "wall_pike_hold",
            name: "Wall Scapular Push & Reach",
            movementPattern: .verticalPush,
            difficultyTier: 1.0,
            primaryMuscles: [.frontDelts: 0.7, .triceps: 0.15, .core: 0.15],
            requiredEquipment: [.wall],
            masterySets: 3, masteryReps: 12, masteryMaxRPE: 7,
            cueMove: "Slide forearms up the wall into a Y-shape while keeping ribs tucked.",
            cueMistake: "Avoid arching your lower back to fake overhead range.",
            startImageName: "wall_pike_hold_start", endImageName: "wall_pike_hold_end"
        ),
        Exercise(
            id: "db_overhead_press",
            name: "Dumbbell Overhead Press",
            movementPattern: .verticalPush,
            difficultyTier: 2.5,
            primaryMuscles: [.frontDelts: 0.65, .triceps: 0.25, .core: 0.1],
            requiredEquipment: [.dumbbells],
            masterySets: 3, masteryReps: 10, masteryMaxRPE: 7,
            cueMove: "Press dumbbells straight overhead until biceps align near your ears.",
            cueMistake: "Do not lean backward; brace your abs and glutes tight.",
            startImageName: "db_overhead_press_start", endImageName: "db_overhead_press_end"
        ),
        Exercise(
            id: "chair_pike_pushup",
            name: "Incline Pike Push-Up",
            movementPattern: .verticalPush,
            difficultyTier: 3.5,
            primaryMuscles: [.frontDelts: 0.6, .triceps: 0.3, .chest: 0.1],
            requiredEquipment: [.none],
            masterySets: 3, masteryReps: 8, masteryMaxRPE: 7,
            cueMove: "Pike hips high, shift weight forward, and lower crown of head toward hands.",
            cueMistake: "Do not drop straight down between hands; angle forward slightly.",
            startImageName: "chair_pike_pushup_start", endImageName: "chair_pike_pushup_end"
        ),
        Exercise(
            id: "elevated_pike_pushup",
            name: "Feet-Elevated Pike Push-Up",
            movementPattern: .verticalPush,
            difficultyTier: 5.5,
            primaryMuscles: [.frontDelts: 0.65, .triceps: 0.25, .core: 0.1],
            requiredEquipment: [.sturdyChair],
            masterySets: 3, masteryReps: 8, masteryMaxRPE: 7,
            cueMove: "Rest toes on a chair, stack hips over shoulders, and press smoothly.",
            cueMistake: "Avoid letting knees bend excessively or rushing the descent.",
            startImageName: "elevated_pike_pushup_start", endImageName: "elevated_pike_pushup_end"
        ),
        Exercise(
            id: "wall_handstand_hold",
            name: "Wall Handstand Hold (Chest-to-Wall)",
            movementPattern: .verticalPush,
            difficultyTier: 7.5,
            primaryMuscles: [.frontDelts: 0.6, .triceps: 0.2, .core: 0.2],
            requiredEquipment: [.wall],
            masterySets: 3, masteryReps: 30, masteryMaxRPE: 7,
            cueMove: "Walk feet up the wall and push tall through your shoulders for 30s.",
            cueMistake: "Do not let ribs flare out; keep body hollow and stacked.",
            startImageName: "wall_handstand_hold_start", endImageName: "wall_handstand_hold_end"
        ),

        // MARK: - Horizontal Pull (6)
        Exercise(
            id: "doorframe_row",
            name: "Doorframe Row",
            movementPattern: .horizontalPull,
            difficultyTier: 1.0,
            primaryMuscles: [.upperBack: 0.5, .lats: 0.3, .biceps: 0.2],
            requiredEquipment: [.doorframe],
            masterySets: 3, masteryReps: 12, masteryMaxRPE: 7,
            cueMove: "Grip the doorframe with feet close, lean back, and pull chest toward hands.",
            cueMistake: "Avoid shrugging your shoulders or pulling only with your wrists.",
            startImageName: "doorframe_row_start", endImageName: "doorframe_row_end"
        ),
        Exercise(
            id: "backpack_row",
            name: "Loaded Backpack Bent-Over Row",
            movementPattern: .horizontalPull,
            difficultyTier: 2.0,
            primaryMuscles: [.lats: 0.45, .upperBack: 0.35, .biceps: 0.2],
            requiredEquipment: [.backpackLoaded],
            masterySets: 3, masteryReps: 12, masteryMaxRPE: 7,
            cueMove: "Hinge hips back with a flat spine and pull the backpack to your ribs.",
            cueMistake: "Do not round your lower back or yank with momentum.",
            startImageName: "backpack_row_start", endImageName: "backpack_row_end"
        ),
        Exercise(
            id: "db_bent_row",
            name: "Dumbbell Bent-Over Row",
            movementPattern: .horizontalPull,
            difficultyTier: 3.0,
            primaryMuscles: [.lats: 0.45, .upperBack: 0.35, .biceps: 0.2],
            requiredEquipment: [.dumbbells],
            masterySets: 3, masteryReps: 10, masteryMaxRPE: 7,
            cueMove: "Hinge 45 degrees and drive elbows back toward your hips, squeezing shoulder blades.",
            cueMistake: "Avoid standing upright mid-set or jerking the weights.",
            startImageName: "db_bent_row_start", endImageName: "db_bent_row_end"
        ),
        Exercise(
            id: "table_row_bent_knee",
            name: "Table Inverted Row (Bent Knees)",
            movementPattern: .horizontalPull,
            difficultyTier: 3.5,
            primaryMuscles: [.upperBack: 0.45, .lats: 0.35, .biceps: 0.2],
            requiredEquipment: [.diningTable],
            masterySets: 3, masteryReps: 10, masteryMaxRPE: 7,
            cueMove: "Lie under a sturdy table, grip the edge, and pull chest to the tabletop.",
            cueMistake: "Test table stability first and never pull from an unbalanced end.",
            startImageName: "table_row_bent_knee_start", endImageName: "table_row_bent_knee_end"
        ),
        Exercise(
            id: "table_row_straight",
            name: "Table Inverted Row (Straight Body)",
            movementPattern: .horizontalPull,
            difficultyTier: 5.0,
            primaryMuscles: [.upperBack: 0.45, .lats: 0.35, .biceps: 0.2],
            requiredEquipment: [.diningTable],
            masterySets: 3, masteryReps: 10, masteryMaxRPE: 7,
            cueMove: "Extend legs straight, squeeze glutes, and pull chest cleanly to the table.",
            cueMistake: "Do not let your hips drop below your torso line.",
            startImageName: "table_row_straight_start", endImageName: "table_row_straight_end"
        ),
        Exercise(
            id: "archer_table_row",
            name: "Archer / Single-Arm Assisted Row",
            movementPattern: .horizontalPull,
            difficultyTier: 7.0,
            primaryMuscles: [.lats: 0.45, .upperBack: 0.35, .biceps: 0.2],
            requiredEquipment: [.diningTable],
            masterySets: 3, masteryReps: 8, masteryMaxRPE: 7,
            cueMove: "Shift weight toward one pulling arm while the opposite arm assists lightly.",
            cueMistake: "Avoid twisting your torso as you reach the top.",
            startImageName: "archer_table_row_start", endImageName: "archer_table_row_end"
        ),

        // MARK: - Vertical Pull (5)
        Exercise(
            id: "dead_hang",
            name: "Passive Dead Hang",
            movementPattern: .verticalPull,
            difficultyTier: 1.5,
            primaryMuscles: [.lats: 0.4, .upperBack: 0.3, .biceps: 0.3],
            requiredEquipment: [.pullupBar],
            masterySets: 3, masteryReps: 30, masteryMaxRPE: 7,
            cueMove: "Grip the bar just outside shoulder width and hang steadily for seconds.",
            cueMistake: "Avoid swinging; keep legs still and slightly in front of you.",
            startImageName: "dead_hang_start", endImageName: "dead_hang_end"
        ),
        Exercise(
            id: "scapular_pull",
            name: "Scapular Pull-Up",
            movementPattern: .verticalPull,
            difficultyTier: 2.5,
            primaryMuscles: [.lats: 0.5, .upperBack: 0.4, .biceps: 0.1],
            requiredEquipment: [.pullupBar],
            masterySets: 3, masteryReps: 10, masteryMaxRPE: 7,
            cueMove: "Keep arms straight and pull shoulder blades down away from your ears.",
            cueMistake: "Do not bend your elbows to cheat the upward movement.",
            startImageName: "scapular_pull_start", endImageName: "scapular_pull_end"
        ),
        Exercise(
            id: "db_pullover",
            name: "Dumbbell Floor Pullover",
            movementPattern: .verticalPull,
            difficultyTier: 3.0,
            primaryMuscles: [.lats: 0.65, .chest: 0.2, .triceps: 0.15],
            requiredEquipment: [.dumbbells],
            masterySets: 3, masteryReps: 12, masteryMaxRPE: 7,
            cueMove: "Reach dumbbell overhead with soft elbows, then pull back over chest using lats.",
            cueMistake: "Keep lower back pressed gently into the floor.",
            startImageName: "db_pullover_start", endImageName: "db_pullover_end"
        ),
        Exercise(
            id: "negative_pullup",
            name: "Negative Pull-Up (5s Lower)",
            movementPattern: .verticalPull,
            difficultyTier: 4.5,
            primaryMuscles: [.lats: 0.55, .biceps: 0.25, .upperBack: 0.2],
            requiredEquipment: [.pullupBar],
            masterySets: 3, masteryReps: 5, masteryMaxRPE: 7,
            cueMove: "Step or jump to chin-over-bar, then lower yourself under control for 5 seconds.",
            cueMistake: "Do not drop quickly through the bottom half of the rep.",
            startImageName: "negative_pullup_start", endImageName: "negative_pullup_end"
        ),
        Exercise(
            id: "strict_pullup",
            name: "Strict Pull-Up",
            movementPattern: .verticalPull,
            difficultyTier: 6.5,
            primaryMuscles: [.lats: 0.55, .biceps: 0.25, .upperBack: 0.2],
            requiredEquipment: [.pullupBar],
            masterySets: 3, masteryReps: 5, masteryMaxRPE: 7,
            cueMove: "Start from a dead hang, drive elbows down, and clear your chin over the bar.",
            cueMistake: "Avoid kipping with your knees or stopping short of full extension.",
            startImageName: "strict_pullup_start", endImageName: "strict_pullup_end"
        ),

        // MARK: - Squat (6)
        Exercise(
            id: "assisted_chair_squat",
            name: "Assisted Chair Box Squat",
            movementPattern: .squat,
            difficultyTier: 1.0,
            primaryMuscles: [.quads: 0.55, .glutes: 0.35, .core: 0.1],
            requiredEquipment: [.sturdyChair],
            masterySets: 3, masteryReps: 12, masteryMaxRPE: 7,
            cueMove: "Tap hips lightly to the chair seat, then stand up through full feet.",
            cueMistake: "Do not plop onto the chair or let knees cave inward.",
            startImageName: "assisted_chair_squat_start", endImageName: "assisted_chair_squat_end"
        ),
        Exercise(
            id: "bodyweight_squat",
            name: "Bodyweight Squat",
            movementPattern: .squat,
            difficultyTier: 2.5,
            primaryMuscles: [.quads: 0.55, .glutes: 0.35, .core: 0.1],
            requiredEquipment: [.none],
            masterySets: 3, masteryReps: 15, masteryMaxRPE: 7,
            cueMove: "Sit hips between your heels until thighs are parallel, keeping chest proud.",
            cueMistake: "Avoid lifting your heels off the floor at the bottom.",
            startImageName: "bodyweight_squat_start", endImageName: "bodyweight_squat_end"
        ),
        Exercise(
            id: "backpack_squat",
            name: "Backpack Front Squat",
            movementPattern: .squat,
            difficultyTier: 3.5,
            primaryMuscles: [.quads: 0.55, .glutes: 0.35, .core: 0.1],
            requiredEquipment: [.backpackLoaded],
            masterySets: 3, masteryReps: 12, masteryMaxRPE: 7,
            cueMove: "Hug the loaded backpack tight to your chest and squat smoothly.",
            cueMistake: "Do not let the weight pull your torso forward.",
            startImageName: "backpack_squat_start", endImageName: "backpack_squat_end"
        ),
        Exercise(
            id: "db_goblet_squat",
            name: "Dumbbell Goblet Squat",
            movementPattern: .squat,
            difficultyTier: 4.5,
            primaryMuscles: [.quads: 0.55, .glutes: 0.35, .core: 0.1],
            requiredEquipment: [.dumbbells],
            masterySets: 3, masteryReps: 12, masteryMaxRPE: 7,
            cueMove: "Hold one dumbbell vertically at chest height and squat deep with elbows inside knees.",
            cueMistake: "Keep heels planted and avoid rounding your upper back.",
            startImageName: "db_goblet_squat_start", endImageName: "db_goblet_squat_end"
        ),
        Exercise(
            id: "split_squat",
            name: "Stationary Split Squat",
            movementPattern: .squat,
            difficultyTier: 5.0,
            primaryMuscles: [.quads: 0.5, .glutes: 0.4, .core: 0.1],
            requiredEquipment: [.none],
            masterySets: 3, masteryReps: 10, masteryMaxRPE: 7,
            cueMove: "Lower back knee softly toward the floor, then drive through the front heel.",
            cueMistake: "Do not walk on a tightrope; keep feet hip-width apart laterally.",
            startImageName: "split_squat_start", endImageName: "split_squat_end"
        ),
        Exercise(
            id: "bulgarian_split_squat",
            name: "Bulgarian Split Squat",
            movementPattern: .squat,
            difficultyTier: 6.5,
            primaryMuscles: [.quads: 0.5, .glutes: 0.4, .core: 0.1],
            requiredEquipment: [.sturdyChair],
            masterySets: 3, masteryReps: 10, masteryMaxRPE: 7,
            cueMove: "Rest rear laces on a chair behind you and lower front thigh to parallel.",
            cueMistake: "Keep 80% of your weight in the front leg—avoid pushing off the chair.",
            startImageName: "bulgarian_split_squat_start", endImageName: "bulgarian_split_squat_end"
        ),

        // MARK: - Hinge (5)
        Exercise(
            id: "glute_bridge",
            name: "Two-Leg Glute Bridge",
            movementPattern: .hinge,
            difficultyTier: 1.0,
            primaryMuscles: [.glutes: 0.6, .hamstrings: 0.3, .core: 0.1],
            requiredEquipment: [.none],
            masterySets: 3, masteryReps: 15, masteryMaxRPE: 7,
            cueMove: "Drive through heels to lift hips until shoulders, hips, and knees align.",
            cueMistake: "Do not over-arch your lower back at the top; squeeze glutes instead.",
            startImageName: "glute_bridge_start", endImageName: "glute_bridge_end"
        ),
        Exercise(
            id: "wall_hip_hinge",
            name: "Bodyweight Good Morning",
            movementPattern: .hinge,
            difficultyTier: 2.0,
            primaryMuscles: [.hamstrings: 0.55, .glutes: 0.35, .core: 0.1],
            requiredEquipment: [.none],
            masterySets: 3, masteryReps: 15, masteryMaxRPE: 7,
            cueMove: "Push hips straight back with soft knees until you feel a hamstring stretch.",
            cueMistake: "Keep your spine neutral—do not round your upper back.",
            startImageName: "wall_hip_hinge_start", endImageName: "wall_hip_hinge_end"
        ),
        Exercise(
            id: "db_rdl",
            name: "Dumbbell Romanian Deadlift",
            movementPattern: .hinge,
            difficultyTier: 3.5,
            primaryMuscles: [.hamstrings: 0.55, .glutes: 0.35, .upperBack: 0.1],
            requiredEquipment: [.dumbbells],
            masterySets: 3, masteryReps: 12, masteryMaxRPE: 7,
            cueMove: "Glide dumbbells down your thighs by pushing hips back, then snap hips forward.",
            cueMistake: "Do not let the dumbbells drift away from your legs.",
            startImageName: "db_rdl_start", endImageName: "db_rdl_end"
        ),
        Exercise(
            id: "single_leg_glute_bridge",
            name: "Single-Leg Glute Bridge",
            movementPattern: .hinge,
            difficultyTier: 4.5,
            primaryMuscles: [.glutes: 0.6, .hamstrings: 0.3, .core: 0.1],
            requiredEquipment: [.none],
            masterySets: 3, masteryReps: 10, masteryMaxRPE: 7,
            cueMove: "Hug one knee lightly and press through the planted heel to lock out hips.",
            cueMistake: "Avoid letting your pelvis tilt sideways.",
            startImageName: "single_leg_glute_bridge_start", endImageName: "single_leg_glute_bridge_end"
        ),
        Exercise(
            id: "single_leg_rdl",
            name: "Single-Leg Romanian Deadlift",
            movementPattern: .hinge,
            difficultyTier: 6.0,
            primaryMuscles: [.hamstrings: 0.5, .glutes: 0.4, .core: 0.1],
            requiredEquipment: [.none],
            masterySets: 3, masteryReps: 10, masteryMaxRPE: 7,
            cueMove: "Reach your back heel toward the wall behind you as your torso tips forward.",
            cueMistake: "Keep hips square to the floor rather than opening outward.",
            startImageName: "single_leg_rdl_start", endImageName: "single_leg_rdl_end"
        ),

        // MARK: - Core (5)
        Exercise(
            id: "dead_bug",
            name: "Dead Bug",
            movementPattern: .core,
            difficultyTier: 1.0,
            primaryMuscles: [.core: 1.0],
            requiredEquipment: [.none],
            masterySets: 3, masteryReps: 12, masteryMaxRPE: 7,
            cueMove: "Press lower back flat into the floor while extending opposite arm and leg.",
            cueMistake: "Stop extending the leg if your lower back begins to arch off the floor.",
            startImageName: "dead_bug_start", endImageName: "dead_bug_end"
        ),
        Exercise(
            id: "incline_plank",
            name: "Chair Incline Plank",
            movementPattern: .core,
            difficultyTier: 2.0,
            primaryMuscles: [.core: 0.8, .frontDelts: 0.2],
            requiredEquipment: [.sturdyChair],
            masterySets: 3, masteryReps: 30, masteryMaxRPE: 7,
            cueMove: "Brace abs and glutes on a sturdy chair for 30 seconds with steady breathing.",
            cueMistake: "Do not let your hips pike up or sag down.",
            startImageName: "incline_plank_start", endImageName: "incline_plank_end"
        ),
        Exercise(
            id: "floor_plank",
            name: "Forearm Plank",
            movementPattern: .core,
            difficultyTier: 3.5,
            primaryMuscles: [.core: 0.85, .frontDelts: 0.15],
            requiredEquipment: [.none],
            masterySets: 3, masteryReps: 40, masteryMaxRPE: 7,
            cueMove: "Pull elbows toward toes isometrically to lock your torso rigid for 40 seconds.",
            cueMistake: "Avoid holding your breath or dropping your head.",
            startImageName: "floor_plank_start", endImageName: "floor_plank_end"
        ),
        Exercise(
            id: "hollow_body_hold",
            name: "Hollow Body Hold",
            movementPattern: .core,
            difficultyTier: 5.0,
            primaryMuscles: [.core: 1.0],
            requiredEquipment: [.none],
            masterySets: 3, masteryReps: 30, masteryMaxRPE: 7,
            cueMove: "Lift shoulder blades and straight legs slightly while gluing lower back down.",
            cueMistake: "Bend knees slightly if your lower back lifts off the mat.",
            startImageName: "hollow_body_hold_start", endImageName: "hollow_body_hold_end"
        ),
        Exercise(
            id: "hanging_knee_raise",
            name: "Hanging Knee Raise",
            movementPattern: .core,
            difficultyTier: 6.5,
            primaryMuscles: [.core: 0.85, .lats: 0.15],
            requiredEquipment: [.pullupBar],
            masterySets: 3, masteryReps: 10, masteryMaxRPE: 7,
            cueMove: "Curl your pelvis up so knees rise toward your chest without swinging.",
            cueMistake: "Avoid using momentum to kick your legs upward.",
            startImageName: "hanging_knee_raise_start", endImageName: "hanging_knee_raise_end"
        ),

        // MARK: - Dynamic Joint Prep / Mobility Drills (4)
        Exercise(
            id: "scapular_wall_slides",
            name: "Scapular Wall Slides",
            movementPattern: .verticalPush,
            difficultyTier: 0.5,
            primaryMuscles: [.upperBack: 0.5, .frontDelts: 0.5],
            requiredEquipment: [.wall],
            masterySets: 1, masteryReps: 10, masteryMaxRPE: 5,
            cueMove: "Glide wrists and elbows up the wall slowly to warm up shoulder blades.",
            cueMistake: "Keep ribs down and neck relaxed.",
            startImageName: "scapular_wall_slides_start", endImageName: "scapular_wall_slides_end",
            isMobilityDrill: true
        ),
        Exercise(
            id: "cat_cow_thoracic",
            name: "Cat-Cow Thoracic Mobility",
            movementPattern: .core,
            difficultyTier: 0.5,
            primaryMuscles: [.core: 0.6, .upperBack: 0.4],
            requiredEquipment: [.none],
            masterySets: 1, masteryReps: 10, masteryMaxRPE: 5,
            cueMove: "Alternate arching and rounding your spine smoothly with deep breaths.",
            cueMistake: "Move through your mid-back, not just your neck.",
            startImageName: "cat_cow_thoracic_start", endImageName: "cat_cow_thoracic_end",
            isMobilityDrill: true
        ),
        Exercise(
            id: "worlds_greatest_stretch",
            name: "Lunge & Thoracic Reach",
            movementPattern: .squat,
            difficultyTier: 0.5,
            primaryMuscles: [.glutes: 0.4, .quads: 0.3, .hamstrings: 0.3],
            requiredEquipment: [.none],
            masterySets: 1, masteryReps: 6, masteryMaxRPE: 5,
            cueMove: "Step into a long lunge and rotate your inside arm toward the ceiling.",
            cueMistake: "Keep your back knee lifted and breathe into the hip stretch.",
            startImageName: "worlds_greatest_stretch_start", endImageName: "worlds_greatest_stretch_end",
            isMobilityDrill: true
        ),
        Exercise(
            id: "wrist_circles_prep",
            name: "Quadruped Wrist Rocks",
            movementPattern: .horizontalPush,
            difficultyTier: 0.5,
            primaryMuscles: [.frontDelts: 0.5, .triceps: 0.5],
            requiredEquipment: [.none],
            masterySets: 1, masteryReps: 10, masteryMaxRPE: 5,
            cueMove: "On hands and knees, rock shoulders gently forward over fingers and back.",
            cueMistake: "Stop before any sharp wrist pinch; keep palms flat.",
            startImageName: "wrist_circles_prep_start", endImageName: "wrist_circles_prep_end",
            isMobilityDrill: true
        )
    ]

    static let edges: [ProgressionEdge] = [
        // Horizontal Push DAG
        ProgressionEdge(fromExerciseId: "wall_pushup", toExerciseId: "counter_incline_pushup", edgeType: .bodyweightStep),
        ProgressionEdge(fromExerciseId: "counter_incline_pushup", toExerciseId: "chair_incline_pushup", edgeType: .bodyweightStep),
        ProgressionEdge(fromExerciseId: "chair_incline_pushup", toExerciseId: "db_floor_press", edgeType: .dumbbellBridge),
        ProgressionEdge(fromExerciseId: "chair_incline_pushup", toExerciseId: "knee_pushup", edgeType: .bodyweightStep),
        ProgressionEdge(fromExerciseId: "db_floor_press", toExerciseId: "full_pushup", edgeType: .dumbbellBridge),
        ProgressionEdge(fromExerciseId: "knee_pushup", toExerciseId: "full_pushup", edgeType: .bodyweightStep),
        ProgressionEdge(fromExerciseId: "full_pushup", toExerciseId: "diamond_pushup", edgeType: .bodyweightStep),

        // Vertical Push DAG
        ProgressionEdge(fromExerciseId: "wall_pike_hold", toExerciseId: "db_overhead_press", edgeType: .dumbbellBridge),
        ProgressionEdge(fromExerciseId: "wall_pike_hold", toExerciseId: "chair_pike_pushup", edgeType: .bodyweightStep),
        ProgressionEdge(fromExerciseId: "db_overhead_press", toExerciseId: "chair_pike_pushup", edgeType: .dumbbellBridge),
        ProgressionEdge(fromExerciseId: "chair_pike_pushup", toExerciseId: "elevated_pike_pushup", edgeType: .bodyweightStep),
        ProgressionEdge(fromExerciseId: "elevated_pike_pushup", toExerciseId: "wall_handstand_hold", edgeType: .bodyweightStep),

        // Horizontal Pull DAG
        ProgressionEdge(fromExerciseId: "doorframe_row", toExerciseId: "backpack_row", edgeType: .bodyweightStep),
        ProgressionEdge(fromExerciseId: "doorframe_row", toExerciseId: "db_bent_row", edgeType: .dumbbellBridge),
        ProgressionEdge(fromExerciseId: "doorframe_row", toExerciseId: "table_row_bent_knee", edgeType: .bodyweightStep),
        ProgressionEdge(fromExerciseId: "backpack_row", toExerciseId: "table_row_bent_knee", edgeType: .bodyweightStep),
        ProgressionEdge(fromExerciseId: "db_bent_row", toExerciseId: "table_row_straight", edgeType: .dumbbellBridge),
        ProgressionEdge(fromExerciseId: "table_row_bent_knee", toExerciseId: "table_row_straight", edgeType: .bodyweightStep),
        ProgressionEdge(fromExerciseId: "table_row_straight", toExerciseId: "archer_table_row", edgeType: .bodyweightStep),

        // Vertical Pull DAG
        ProgressionEdge(fromExerciseId: "dead_hang", toExerciseId: "scapular_pull", edgeType: .bodyweightStep),
        ProgressionEdge(fromExerciseId: "scapular_pull", toExerciseId: "negative_pullup", edgeType: .bodyweightStep),
        ProgressionEdge(fromExerciseId: "db_pullover", toExerciseId: "negative_pullup", edgeType: .dumbbellBridge),
        ProgressionEdge(fromExerciseId: "negative_pullup", toExerciseId: "strict_pullup", edgeType: .bodyweightStep),

        // Squat DAG
        ProgressionEdge(fromExerciseId: "assisted_chair_squat", toExerciseId: "bodyweight_squat", edgeType: .bodyweightStep),
        ProgressionEdge(fromExerciseId: "bodyweight_squat", toExerciseId: "backpack_squat", edgeType: .bodyweightStep),
        ProgressionEdge(fromExerciseId: "bodyweight_squat", toExerciseId: "db_goblet_squat", edgeType: .dumbbellBridge),
        ProgressionEdge(fromExerciseId: "bodyweight_squat", toExerciseId: "split_squat", edgeType: .bodyweightStep),
        ProgressionEdge(fromExerciseId: "backpack_squat", toExerciseId: "split_squat", edgeType: .bodyweightStep),
        ProgressionEdge(fromExerciseId: "db_goblet_squat", toExerciseId: "bulgarian_split_squat", edgeType: .dumbbellBridge),
        ProgressionEdge(fromExerciseId: "split_squat", toExerciseId: "bulgarian_split_squat", edgeType: .bodyweightStep),

        // Hinge DAG
        ProgressionEdge(fromExerciseId: "glute_bridge", toExerciseId: "wall_hip_hinge", edgeType: .bodyweightStep),
        ProgressionEdge(fromExerciseId: "wall_hip_hinge", toExerciseId: "db_rdl", edgeType: .dumbbellBridge),
        ProgressionEdge(fromExerciseId: "wall_hip_hinge", toExerciseId: "single_leg_glute_bridge", edgeType: .bodyweightStep),
        ProgressionEdge(fromExerciseId: "db_rdl", toExerciseId: "single_leg_rdl", edgeType: .dumbbellBridge),
        ProgressionEdge(fromExerciseId: "single_leg_glute_bridge", toExerciseId: "single_leg_rdl", edgeType: .bodyweightStep),

        // Core DAG
        ProgressionEdge(fromExerciseId: "dead_bug", toExerciseId: "incline_plank", edgeType: .bodyweightStep),
        ProgressionEdge(fromExerciseId: "dead_bug", toExerciseId: "floor_plank", edgeType: .bodyweightStep),
        ProgressionEdge(fromExerciseId: "incline_plank", toExerciseId: "floor_plank", edgeType: .bodyweightStep),
        ProgressionEdge(fromExerciseId: "floor_plank", toExerciseId: "hollow_body_hold", edgeType: .bodyweightStep),
        ProgressionEdge(fromExerciseId: "hollow_body_hold", toExerciseId: "hanging_knee_raise", edgeType: .bodyweightStep)
    ]

    static func defaultGoals() -> [FitnessGoal] {
        [
            FitnessGoal(
                id: "goal_strict_pushup",
                title: "10 Strict Push-Ups",
                targetExerciseId: "full_pushup",
                targetReps: 10,
                targetWeightLbs: 0,
                isActive: true,
                isCompleted: false,
                createdAt: Date()
            ),
            FitnessGoal(
                id: "goal_strict_pullup",
                title: "1 Strict Pull-Up",
                targetExerciseId: "strict_pullup",
                targetReps: 1,
                targetWeightLbs: 0,
                isActive: false,
                isCompleted: false,
                createdAt: Date()
            ),
            FitnessGoal(
                id: "goal_goblet_squat",
                title: "20 Goblet Squats (25 lb)",
                targetExerciseId: "db_goblet_squat",
                targetReps: 20,
                targetWeightLbs: 25,
                isActive: false,
                isCompleted: false,
                createdAt: Date()
            )
        ]
    }
}
