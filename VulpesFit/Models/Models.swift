import Foundation

enum MuscleGroup: String, Codable, CaseIterable, Identifiable, Sendable {
    case chestTriceps = "Chest & Triceps"
    case shouldersTriceps = "Shoulders & Triceps"
    case backBiceps = "Back & Biceps"
    case compoundUpper = "Compound Upper Body"
    case lowerBody = "Quadriceps, Glutes & Hamstrings"
    case coreMidline = "Core & Midline"
    case isometricHolds = "Full-Body & Isometric Holds"

    var id: String { rawValue }

    var shortName: String {
        switch self {
        case .chestTriceps: return "Chest"
        case .shouldersTriceps: return "Shoulders"
        case .backBiceps: return "Back & Arms"
        case .compoundUpper: return "Muscle-Up"
        case .lowerBody: return "Legs"
        case .coreMidline: return "Core"
        case .isometricHolds: return "Statics"
        }
    }
}

enum WorkoutDay: String, Codable, CaseIterable, Identifiable, Sendable {
    case a = "A"
    case b = "B"
    case c = "C"

    var id: String { rawValue }

    var dayNumber: Int {
        switch self {
        case .a: return 1
        case .b: return 2
        case .c: return 3
        }
    }

    var title: String { "Day \(dayNumber)" }

    var subtitle: String {
        switch self {
        case .a: return "Push • Shoulders • Squat • Core"
        case .b: return "Pull • Hinge • Obliques • Front Lever"
        case .c: return "Dips • Lunges • Calves • Leg Raises"
        }
    }

    var next: WorkoutDay {
        switch self {
        case .a: return .b
        case .b: return .c
        case .c: return .a
        }
    }
}

enum TrackingType: String, Codable, Sendable {
    case reps
    case seconds

    var unitLabel: String {
        switch self {
        case .reps: return "reps"
        case .seconds: return "sec"
        }
    }
}

struct ExerciseStep: Identifiable, Codable, Hashable, Sendable {
    let id: String
    let ladderId: String
    let tier: Int
    let name: String
    let trackingType: TrackingType
    let checkpointTarget: Int
    let targetSets: Int
    let equipmentNote: String

    var targetLabel: String {
        "\(targetSets) × \(checkpointTarget) \(trackingType.unitLabel)"
    }
}

struct ExerciseLadder: Identifiable, Codable, Hashable, Sendable {
    let id: String
    let name: String
    let muscleGroup: MuscleGroup
    let workoutDay: WorkoutDay
    let steps: [ExerciseStep]

    func step(forTier tier: Int) -> ExerciseStep {
        let clamped = max(1, min(steps.count, tier))
        return steps[clamped - 1]
    }
}

struct LadderProgress: Codable, Hashable, Sendable {
    var ladderId: String
    var currentTier: Int
    var xp: Int
    var pendingSkillCheckTier: Int?
    var bestPerformance: Int
    var calibratedInWeek1: Bool
    var lastUpdated: Date
}

enum Week1CalibrationRating: String, Codable, CaseIterable, Sendable {
    case cantDoYet = "Can't Do Yet"
    case partialModerate = "Partial / Moderate"
    case hitTargetCleanly = "Hit Target Cleanly"
}

struct LoggedSet: Identifiable, Codable, Hashable, Sendable {
    let id: String
    let ladderId: String
    let tier: Int
    let value: Int
    let timestamp: Date
}

struct CompletedWorkout: Identifiable, Codable, Hashable, Sendable {
    let id: String
    let workoutDay: WorkoutDay
    let weekNumber: Int
    let isWeek1Placement: Bool
    let completedAt: Date
    let durationSeconds: Int
    let sets: [LoggedSet]
    let skillChecksPassed: Int
    let skillChecksFailed: Int
}

struct AppState: Codable, Sendable {
    var currentWeekNumber: Int
    var nextWorkoutDay: WorkoutDay
    var week1CompletedDays: Set<WorkoutDay>
    var ladderProgress: [String: LadderProgress]
    var completedWorkouts: [CompletedWorkout]
    var totalXP: Int

    var isWeek1PlacementActive: Bool {
        currentWeekNumber == 1 && week1CompletedDays.count < 3
    }
}
