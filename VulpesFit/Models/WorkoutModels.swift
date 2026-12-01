import Foundation

enum EffortRating: Int, Codable, CaseIterable, Sendable {
    case easy = 6
    case solid = 8
    case hard = 10

    var title: String {
        switch self {
        case .easy: return "Easy"
        case .solid: return "Solid"
        case .hard: return "Hard"
        }
    }

    var subtitle: String {
        switch self {
        case .easy: return "RPE 6"
        case .solid: return "RPE 7–8"
        case .hard: return "RPE 9–10"
        }
    }
}

struct FitnessGoal: Identifiable, Codable, Hashable, Sendable {
    var id: String
    var title: String
    var targetExerciseId: String
    var targetReps: Int
    var targetWeightLbs: Double
    var isActive: Bool
    var isCompleted: Bool
    var createdAt: Date
}

struct LoggedSet: Identifiable, Codable, Hashable, Sendable {
    var id: String
    var sessionId: String
    var exerciseId: String
    var setNumber: Int
    var reps: Int
    var weightLbs: Double
    var rpe: Int
    var timestamp: Date
}

struct WorkoutSession: Identifiable, Codable, Hashable, Sendable {
    var id: String
    var startedAt: Date
    var completedAt: Date?
    var durationSeconds: Int
    var focusPatterns: [MovementPattern]
    var estimatedCalories: Double
    var notes: String
    var sets: [LoggedSet]
}

struct UserNodeProgress: Identifiable, Codable, Hashable, Sendable {
    var id: String { exerciseId }
    var exerciseId: String
    var isUnlocked: Bool
    var isMastered: Bool
    var bestReps: Int
    var bestWeightLbs: Double
    var unlockedAt: Date?
    var masteredAt: Date?
}

enum SessionBlockKind: String, Codable, Sendable {
    case jointPrep = "Dynamic Joint Prep"
    case primaryGoal = "Primary Goal Work"
    case antagonistSuperset = "Antagonist Balance"
    case accessoryFinisher = "Accessory Finisher"
}

struct PlannedExerciseBlock: Identifiable, Hashable, Sendable {
    let id: String
    let kind: SessionBlockKind
    let exercise: Exercise
    let targetSets: Int
    let targetReps: Int
    let targetWeightLbs: Double
    let restSeconds: Int
    let supersetPairName: String?
}

struct PlannedWorkout: Identifiable, Sendable {
    let id: String
    let title: String
    let estimatedMinutes: Int
    let blocks: [PlannedExerciseBlock]
    let focusPatterns: [MovementPattern]
}

struct FullStateSnapshot: Codable, Sendable {
    let exportedAt: Date
    let schemaVersion: Int
    let profiles: [EquipmentProfile]
    let goals: [FitnessGoal]
    let nodeProgress: [UserNodeProgress]
    let sessions: [WorkoutSession]
    let hasCompletedOnboarding: Bool
}
