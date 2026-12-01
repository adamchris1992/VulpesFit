import XCTest
@testable import VulpesFit

final class VulpesFitTests: XCTestCase {
    private var tempDBURL: URL!
    private var database: SQLiteDatabase!

    override func setUpWithError() throws {
        tempDBURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("vulpesfit_test_\(UUID().uuidString).sqlite")
        database = try SQLiteDatabase(databaseURL: tempDBURL)
    }

    override func tearDownWithError() throws {
        database = nil
        if let tempDBURL {
            try? FileManager.default.removeItem(at: tempDBURL)
        }
    }

    func testSeededCatalogAndDAGIntegrity() throws {
        let exercises = try database.fetchExercises()
        let edges = try database.fetchEdges()

        XCTAssertGreaterThanOrEqual(exercises.count, 35)
        XCTAssertFalse(edges.isEmpty)

        let ids = Set(exercises.map(\.id))
        for edge in edges {
            XCTAssertTrue(ids.contains(edge.fromExerciseId), "Missing fromExerciseId: \(edge.fromExerciseId)")
            XCTAssertTrue(ids.contains(edge.toExerciseId), "Missing toExerciseId: \(edge.toExerciseId)")
        }
    }

    func testPathfinderEquipmentFilteringAndBridging() throws {
        let exercises = try database.fetchExercises()
        let edges = try database.fetchEdges()

        // Bodyweight-only path from wall_pushup -> full_pushup
        let bodyweightGear: Set<EquipmentItem> = [.none, .wall, .diningTable, .sturdyChair]
        let pathNoDB = Pathfinder.shortestPath(
            from: ["wall_pushup"],
            to: "full_pushup",
            exercises: exercises,
            edges: edges,
            equipment: bodyweightGear
        )
        XCTAssertFalse(pathNoDB.isEmpty)
        XCTAssertEqual(pathNoDB.first?.id, "wall_pushup")
        XCTAssertEqual(pathNoDB.last?.id, "full_pushup")
        XCTAssertFalse(pathNoDB.contains(where: { $0.id == "db_floor_press" }))

        // Without pullupBar, strict_pullup should be unreachable
        let pathNoBar = Pathfinder.shortestPath(
            from: ["dead_hang"],
            to: "strict_pullup",
            exercises: exercises,
            edges: edges,
            equipment: [.none, .wall]
        )
        XCTAssertTrue(pathNoBar.isEmpty)

        // With pullupBar, strict_pullup is reachable
        let pathWithBar = Pathfinder.shortestPath(
            from: ["dead_hang"],
            to: "strict_pullup",
            exercises: exercises,
            edges: edges,
            equipment: [.none, .pullupBar]
        )
        XCTAssertEqual(pathWithBar.map(\.id), ["dead_hang", "scapular_pull", "negative_pullup", "strict_pullup"])
    }

    func testFatigueEngineExponentialDecay() throws {
        let exercises = Dictionary(uniqueKeysWithValues: try database.fetchExercises().map { ($0.id, $0) })
        let now = Date()
        let recentSet = LoggedSet(
            id: "s1", sessionId: "sess1", exerciseId: "full_pushup",
            setNumber: 1, reps: 10, weightLbs: 0, rpe: 9,
            timestamp: now.addingTimeInterval(-2 * 3600)
        )
        let oldSet = LoggedSet(
            id: "s2", sessionId: "sess2", exerciseId: "bodyweight_squat",
            setNumber: 1, reps: 15, weightLbs: 0, rpe: 8,
            timestamp: now.addingTimeInterval(-5 * 24 * 3600)
        )

        let sessions = [
            WorkoutSession(id: "sess1", startedAt: now, completedAt: now, durationSeconds: 600, focusPatterns: [.horizontalPush], estimatedCalories: 50, notes: "", sets: [recentSet]),
            WorkoutSession(id: "sess2", startedAt: now, completedAt: now, durationSeconds: 600, focusPatterns: [.squat], estimatedCalories: 50, notes: "", sets: [oldSet])
        ]

        let fatigue = FatigueEngine.residualFatigue(sessions: sessions, exercises: exercises, referenceDate: now)
        XCTAssertGreaterThan(fatigue[.chest] ?? 0, fatigue[.quads] ?? 0)
    }

    func testSessionGeneratorStructure() throws {
        let exercises = try database.fetchExercises()
        let edges = try database.fetchEdges()
        let goals = try database.fetchGoals()
        let progressList = try database.fetchNodeProgress()
        let progress = Dictionary(uniqueKeysWithValues: progressList.map { ($0.exerciseId, $0) })

        let plan = SessionGenerator.generateSession(
            exercises: exercises,
            edges: edges,
            profile: .livingRoomDefault,
            activeGoal: goals.first,
            progress: progress,
            recentSessions: []
        )

        XCTAssertTrue(plan.blocks.contains(where: { $0.kind == .jointPrep }))
        XCTAssertTrue(plan.blocks.contains(where: { $0.kind == .primaryGoal }))
        XCTAssertTrue(plan.blocks.contains(where: { $0.kind == .antagonistSuperset }))
        XCTAssertTrue(plan.blocks.contains(where: { $0.kind == .accessoryFinisher }))
    }

    func testProgressionAndRegression() throws {
        let exercises = try database.fetchExercises()
        let edges = try database.fetchEdges()
        let wallPushup = try XCTUnwrap(exercises.first(where: { $0.id == "wall_pushup" }))
        let gear: Set<EquipmentItem> = [.none, .wall, .diningTable]

        let sets = (1...3).map { idx in
            LoggedSet(id: "set_\(idx)", sessionId: "s", exerciseId: "wall_pushup", setNumber: idx, reps: 12, weightLbs: 0, rpe: 7, timestamp: Date())
        }

        let outcome = ProgressionEngine.evaluateMastery(
            for: wallPushup,
            sets: sets,
            allExercises: exercises,
            edges: edges,
            equipment: gear,
            currentProgress: [:]
        )
        XCTAssertEqual(outcome.masteredExercise?.id, "wall_pushup")
        XCTAssertTrue(outcome.newlyUnlockedExercises.contains(where: { $0.id == "counter_incline_pushup" }))

        let counterPushup = try XCTUnwrap(exercises.first(where: { $0.id == "counter_incline_pushup" }))
        let reg = ProgressionEngine.regressionExercise(for: counterPushup, allExercises: exercises, edges: edges, equipment: gear)
        XCTAssertEqual(reg?.id, "wall_pushup")
    }

    func testJSONAndCSVExportRoundTrip() throws {
        let json = try database.exportJSONSnapshot()
        XCTAssertFalse(json.isEmpty)
        try database.importJSONSnapshot(json)

        let csv = try database.exportWorkoutCSV()
        let csvString = String(data: csv, encoding: .utf8)
        XCTAssertTrue(csvString?.contains("session_id,started_at") ?? false)
    }
}
