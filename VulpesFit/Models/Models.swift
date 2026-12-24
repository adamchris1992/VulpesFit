import Foundation

enum WorkoutDay: String, Codable, CaseIterable, Identifiable, Sendable {
    case day1 = "day1"
    case day2 = "day2"
    case day3 = "day3"

    var id: String { rawValue }

    var number: Int {
        switch self {
        case .day1: return 1
        case .day2: return 2
        case .day3: return 3
        }
    }

    var title: String {
        "Day \(number)"
    }

    var subtitle: String {
        switch self {
        case .day1: return "Pull • Push • Squat • Row • Hinge • Core"
        case .day2: return "Push • Row • Hinge • Push • Squat • Core"
        case .day3: return "Push • Pull • Squat • Push • Hinge • Core"
        }
    }

    var next: WorkoutDay {
        switch self {
        case .day1: return .day2
        case .day2: return .day3
        case .day3: return .day1
        }
    }
}

struct ExerciseLadder: Identifiable, Codable, Hashable, Sendable {
    let id: String
    let name: String
    let targetMuscles: String
    let tiers: [String] // Ordered easy (index 0) -> hard (index 9)

    func clampedIndex(_ index: Int) -> Int {
        max(0, min(tiers.count - 1, index))
    }

    func exerciseName(at index: Int) -> String {
        tiers[clampedIndex(index)]
    }
}

struct CompletedExercise: Identifiable, Codable, Hashable, Sendable {
    let id: String
    let ladderId: String
    let ladderName: String
    let tierIndex: Int
    let exerciseName: String
}

struct CompletedWorkout: Identifiable, Codable, Hashable, Sendable {
    let id: String
    let day: WorkoutDay
    let weekNumber: Int
    let completedAt: Date
    let exercises: [CompletedExercise]
}

struct AppState: Codable, Sendable {
    var weekNumber: Int
    var nextDay: WorkoutDay
    var currentTierByLadder: [String: Int] // 0-based tier index per ladder
    var history: [CompletedWorkout]
}
