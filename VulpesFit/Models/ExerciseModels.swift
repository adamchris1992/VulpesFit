import Foundation

enum MovementPattern: String, Codable, CaseIterable, Sendable, Identifiable {
    case horizontalPush = "horizontal_push"
    case verticalPush = "vertical_push"
    case horizontalPull = "horizontal_pull"
    case verticalPull = "vertical_pull"
    case squat = "squat"
    case hinge = "hinge"
    case core = "core"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .horizontalPush: return "Horizontal Push"
        case .verticalPush: return "Vertical Push"
        case .horizontalPull: return "Horizontal Pull"
        case .verticalPull: return "Vertical Pull"
        case .squat: return "Squat"
        case .hinge: return "Hinge"
        case .core: return "Core"
        }
    }

    var shortName: String {
        switch self {
        case .horizontalPush: return "Push"
        case .verticalPush: return "Overhead"
        case .horizontalPull: return "Row"
        case .verticalPull: return "Pull-Up"
        case .squat: return "Squat"
        case .hinge: return "Hinge"
        case .core: return "Core"
        }
    }

    var antagonist: MovementPattern {
        switch self {
        case .horizontalPush: return .horizontalPull
        case .horizontalPull: return .horizontalPush
        case .verticalPush: return .verticalPull
        case .verticalPull: return .verticalPush
        case .squat: return .hinge
        case .hinge: return .squat
        case .core: return .core
        }
    }
}

enum EquipmentItem: String, Codable, CaseIterable, Sendable, Identifiable {
    case none
    case wall
    case sturdyChair = "sturdy_chair"
    case diningTable = "dining_table"
    case doorframe
    case backpackLoaded = "backpack_loaded"
    case dumbbells
    case pullupBar = "pullup_bar"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .none: return "No Gear"
        case .wall: return "Wall"
        case .sturdyChair: return "Sturdy Chair"
        case .diningTable: return "Dining Table"
        case .doorframe: return "Doorframe"
        case .backpackLoaded: return "Loaded Backpack"
        case .dumbbells: return "Dumbbells"
        case .pullupBar: return "Pull-Up Bar"
        }
    }

    var iconName: String {
        switch self {
        case .none: return "figure.stand"
        case .wall: return "square.split.2x1"
        case .sturdyChair: return "chair.fill"
        case .diningTable: return "table.furniture.fill"
        case .doorframe: return "door.left.hand.open"
        case .backpackLoaded: return "backpack.fill"
        case .dumbbells: return "dumbbell.fill"
        case .pullupBar: return "figure.play"
        }
    }

    var isHouseholdSurface: Bool {
        switch self {
        case .wall, .sturdyChair, .diningTable, .doorframe, .backpackLoaded:
            return true
        case .none, .dumbbells, .pullupBar:
            return false
        }
    }
}

enum MuscleGroup: String, Codable, CaseIterable, Sendable, Identifiable {
    case chest
    case frontDelts = "front_delts"
    case triceps
    case lats
    case upperBack = "upper_back"
    case biceps
    case quads
    case glutes
    case hamstrings
    case core

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .chest: return "Chest"
        case .frontDelts: return "Shoulders"
        case .triceps: return "Triceps"
        case .lats: return "Lats"
        case .upperBack: return "Upper Back"
        case .biceps: return "Biceps"
        case .quads: return "Quads"
        case .glutes: return "Glutes"
        case .hamstrings: return "Hamstrings"
        case .core: return "Core"
        }
    }
}

enum EdgeType: String, Codable, Sendable {
    case bodyweightStep = "bodyweight_step"
    case dumbbellBridge = "dumbbell_bridge"
}

struct Exercise: Identifiable, Codable, Hashable, Sendable {
    let id: String
    let name: String
    let movementPattern: MovementPattern
    let difficultyTier: Double
    let primaryMuscles: [MuscleGroup: Double]
    let requiredEquipment: [EquipmentItem]
    let masterySets: Int
    let masteryReps: Int
    let masteryMaxRPE: Int
    let cueMove: String
    let cueMistake: String
    let startImageName: String
    let endImageName: String
    var isMobilityDrill: Bool = false

    func isAvailable(with equipment: Set<EquipmentItem>) -> Bool {
        requiredEquipment.allSatisfy { $0 == .none || equipment.contains($0) }
    }
}

struct ProgressionEdge: Identifiable, Codable, Hashable, Sendable {
    var id: String { "\(fromExerciseId)->\(toExerciseId)" }
    let fromExerciseId: String
    let toExerciseId: String
    let edgeType: EdgeType
}

struct EquipmentProfile: Identifiable, Codable, Hashable, Sendable {
    var id: String
    var name: String
    var availableEquipment: Set<EquipmentItem>
    var dumbbellWeightsLbs: [Double]
    var isActive: Bool

    static let livingRoomDefault = EquipmentProfile(
        id: "profile_living_room",
        name: "Living Room",
        availableEquipment: [.none, .wall, .sturdyChair, .diningTable, .doorframe, .backpackLoaded],
        dumbbellWeightsLbs: [10, 15, 20, 25],
        isActive: true
    )

    static let bedroomDefault = EquipmentProfile(
        id: "profile_bedroom",
        name: "Bedroom",
        availableEquipment: [.none, .wall, .sturdyChair, .doorframe, .pullupBar, .dumbbells],
        dumbbellWeightsLbs: [10, 15, 20, 25, 35],
        isActive: false
    )
}
