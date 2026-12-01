import XCTest
@testable import VulpesFit

final class VulpesFitTests: XCTestCase {
    private var tempStateURL: URL!

    override func setUpWithError() throws {
        tempStateURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("vulpesfit_state_test_\(UUID().uuidString).json")
    }

    override func tearDownWithError() throws {
        if let tempStateURL {
            try? FileManager.default.removeItem(at: tempStateURL)
        }
    }

    func testMasterCatalogCompleteness() throws {
        let ladders = MasterCatalog.ladders
        XCTAssertEqual(ladders.count, 19)

        let totalExercises = ladders.reduce(0) { $0 + $1.steps.count }
        XCTAssertGreaterThanOrEqual(totalExercises, 150)

        for ladder in ladders {
            XCTAssertFalse(ladder.steps.isEmpty)
            for (idx, step) in ladder.steps.enumerated() {
                XCTAssertEqual(step.tier, idx + 1)
                XCTAssertEqual(step.ladderId, ladder.id)
            }
        }

        for day in WorkoutDay.allCases {
            XCTAssertFalse(MasterCatalog.ladders(for: day).isEmpty)
        }
    }

    func testWeek1PlacementCalibration() throws {
        let ladder = try XCTUnwrap(MasterCatalog.ladder(id: "standard_pushup"))
        var prog = LadderProgress(
            ladderId: ladder.id,
            currentTier: 2,
            xp: 0,
            pendingSkillCheckTier: nil,
            bestPerformance: 0,
            calibratedInWeek1: false,
            lastUpdated: Date()
        )

        ProgressionLogic.applyWeek1Placement(progress: &prog, ladder: ladder, rating: .hitTargetCleanly, loggedBest: 12)
        XCTAssertTrue(prog.calibratedInWeek1)
        XCTAssertEqual(prog.currentTier, 3)

        ProgressionLogic.applyWeek1Placement(progress: &prog, ladder: ladder, rating: .cantDoYet, loggedBest: 2)
        XCTAssertEqual(prog.currentTier, 2)
    }

    func testCheckpointAndSkillCheckPassAndFail() throws {
        let ladder = try XCTUnwrap(MasterCatalog.ladder(id: "standard_pushup"))
        var prog = LadderProgress(
            ladderId: ladder.id,
            currentTier: 1,
            xp: 0,
            pendingSkillCheckTier: nil,
            bestPerformance: 0,
            calibratedInWeek1: true,
            lastUpdated: Date()
        )

        let target = ladder.step(forTier: 1).checkpointTarget
        let sets = [
            LoggedSet(id: "1", ladderId: ladder.id, tier: 1, value: target, timestamp: Date()),
            LoggedSet(id: "2", ladderId: ladder.id, tier: 1, value: target, timestamp: Date())
        ]

        let triggered = ProgressionLogic.evaluateCheckpoint(progress: &prog, ladder: ladder, sessionSets: sets)
        XCTAssertTrue(triggered)
        XCTAssertEqual(prog.pendingSkillCheckTier, 2)

        // Fail: stays at Tier 1, clears pending check, awards attempt XP
        let failXP = ProgressionLogic.resolveSkillCheck(progress: &prog, ladder: ladder, passed: false, achievedValue: 4)
        XCTAssertEqual(failXP, ProgressionLogic.skillCheckAttemptXP)
        XCTAssertEqual(prog.currentTier, 1)
        XCTAssertNil(prog.pendingSkillCheckTier)

        // Re-trigger and Pass: graduates to Tier 2, awards pass XP
        _ = ProgressionLogic.evaluateCheckpoint(progress: &prog, ladder: ladder, sessionSets: sets)
        let passXP = ProgressionLogic.resolveSkillCheck(progress: &prog, ladder: ladder, passed: true, achievedValue: 12)
        XCTAssertEqual(passXP, ProgressionLogic.skillCheckPassXP)
        XCTAssertEqual(prog.currentTier, 2)
        XCTAssertNil(prog.pendingSkillCheckTier)
    }

    @MainActor
    func testABCRotationAndPersistence() throws {
        let store = LocalStore(stateURL: tempStateURL)
        XCTAssertEqual(store.state.currentWeekNumber, 1)
        XCTAssertEqual(store.state.nextWorkoutDay, .a)
        XCTAssertTrue(store.state.isWeek1PlacementActive)

        store.startWorkout(day: .a)
        _ = store.logSet(ladderId: "standard_pushup", value: 15)
        store.finishWorkout()
        XCTAssertEqual(store.state.nextWorkoutDay, .b)

        store.startWorkout(day: .b)
        store.finishWorkout()
        XCTAssertEqual(store.state.nextWorkoutDay, .c)

        store.startWorkout(day: .c)
        store.finishWorkout()
        XCTAssertEqual(store.state.nextWorkoutDay, .a)
        XCTAssertEqual(store.state.currentWeekNumber, 2)
        XCTAssertFalse(store.state.isWeek1PlacementActive)

        // Reload from disk
        let reloaded = LocalStore(stateURL: tempStateURL)
        XCTAssertEqual(reloaded.state.currentWeekNumber, 2)
        XCTAssertEqual(reloaded.state.completedWorkouts.count, 3)
    }

    func testStatsCalculatorWeekOverWeek() throws {
        let ladders = MasterCatalog.ladders
        let now = Date()
        let w1 = CompletedWorkout(
            id: "w1", workoutDay: .a, weekNumber: 1, isWeek1Placement: true,
            completedAt: now.addingTimeInterval(-7 * 86400), durationSeconds: 1800,
            sets: [LoggedSet(id: "s1", ladderId: "standard_pushup", tier: 1, value: 12, timestamp: now)],
            skillChecksPassed: 0, skillChecksFailed: 0
        )
        let w2 = CompletedWorkout(
            id: "w2", workoutDay: .a, weekNumber: 2, isWeek1Placement: false,
            completedAt: now, durationSeconds: 1800,
            sets: [
                LoggedSet(id: "s2", ladderId: "standard_pushup", tier: 2, value: 20, timestamp: now),
                LoggedSet(id: "s3", ladderId: "anti_extension", tier: 1, value: 30, timestamp: now)
            ],
            skillChecksPassed: 1, skillChecksFailed: 0
        )

        let state = AppState(
            currentWeekNumber: 2,
            nextWorkoutDay: .b,
            week1CompletedDays: [.a, .b, .c],
            ladderProgress: [:],
            completedWorkouts: [w1, w2],
            totalXP: 60
        )

        let sum1 = StatsCalculator.summary(forWeek: 1, state: state, ladders: ladders)
        let sum2 = StatsCalculator.summary(forWeek: 2, state: state, ladders: ladders)
        XCTAssertEqual(sum1.totalReps, 12)
        XCTAssertEqual(sum2.totalReps, 20)
        XCTAssertEqual(sum2.totalHoldSeconds, 30)
        XCTAssertEqual(sum2.skillChecksPassed, 1)
    }
}
