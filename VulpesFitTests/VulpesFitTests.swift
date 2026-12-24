import XCTest
@testable import VulpesFit

@MainActor
final class VulpesFitTests: XCTestCase {
    private func makeTempStore() -> (LocalStore, URL) {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("vulpesfit_test_\(UUID().uuidString).json")
        return (LocalStore(stateURL: url), url)
    }

    func testCatalogStructure() {
        XCTAssertEqual(MasterCatalog.ladders.count, 8)
        for ladder in MasterCatalog.ladders {
            XCTAssertEqual(ladder.tiers.count, 10, "Ladder \(ladder.id) should have 10 tiers")
        }

        for day in WorkoutDay.allCases {
            let dayLadders = MasterCatalog.ladders(for: day)
            XCTAssertEqual(dayLadders.count, 6, "\(day.title) should have 6 exercises")
        }
    }

    func testDefaultStateStartsAtWeek1Day1Tier0() {
        let (store, url) = makeTempStore()
        defer { try? FileManager.default.removeItem(at: url) }

        XCTAssertEqual(store.state.weekNumber, 1)
        XCTAssertEqual(store.state.nextDay, .day1)
        XCTAssertTrue(store.state.history.isEmpty)

        for ladder in MasterCatalog.ladders {
            XCTAssertEqual(store.tierIndex(for: ladder.id), 0)
        }
    }

    func testManualTierSelectionAndClamping() {
        let (store, url) = makeTempStore()
        defer { try? FileManager.default.removeItem(at: url) }

        store.setTier(ladderId: "horizontal_push", index: 6)
        XCTAssertEqual(store.tierIndex(for: "horizontal_push"), 6)
        XCTAssertEqual(
            store.currentExercise(for: MasterCatalog.ladder(id: "horizontal_push")!),
            "Ring push-up (turn-out at top)"
        )

        // Freely move back down
        store.setTier(ladderId: "horizontal_push", index: 2)
        XCTAssertEqual(store.tierIndex(for: "horizontal_push"), 2)

        // Clamp bounds
        store.setTier(ladderId: "horizontal_push", index: -5)
        XCTAssertEqual(store.tierIndex(for: "horizontal_push"), 0)
        store.setTier(ladderId: "horizontal_push", index: 99)
        XCTAssertEqual(store.tierIndex(for: "horizontal_push"), 9)
    }

    func testCompleteWorkoutAdvancesDayAndPersists() {
        let (store, url) = makeTempStore()
        defer { try? FileManager.default.removeItem(at: url) }

        store.setTier(ladderId: "vertical_pull", index: 4)
        store.toggleChecked(ladderId: "vertical_pull")
        XCTAssertTrue(store.checkedLadderIds.contains("vertical_pull"))

        // Day 1 -> Day 2
        store.completeCurrentWorkout()
        XCTAssertEqual(store.state.weekNumber, 1)
        XCTAssertEqual(store.state.nextDay, .day2)
        XCTAssertTrue(store.checkedLadderIds.isEmpty)
        XCTAssertEqual(store.state.history.count, 1)
        XCTAssertEqual(store.state.history[0].day, .day1)
        XCTAssertEqual(store.state.history[0].exercises.count, 6)
        XCTAssertEqual(store.state.history[0].exercises[0].exerciseName, "Strict pronated pull-up")

        // Day 2 -> Day 3 -> Week 2 Day 1
        store.completeCurrentWorkout()
        XCTAssertEqual(store.state.nextDay, .day3)
        store.completeCurrentWorkout()
        XCTAssertEqual(store.state.nextDay, .day1)
        XCTAssertEqual(store.state.weekNumber, 2)
        XCTAssertEqual(store.state.history.count, 3)

        // Reload from disk and verify persistence
        let reloaded = LocalStore(stateURL: url)
        XCTAssertEqual(reloaded.state.weekNumber, 2)
        XCTAssertEqual(reloaded.state.nextDay, .day1)
        XCTAssertEqual(reloaded.tierIndex(for: "vertical_pull"), 4)
        XCTAssertEqual(reloaded.state.history.count, 3)
    }

    func testDeleteHistoryEntry() {
        let (store, url) = makeTempStore()
        defer { try? FileManager.default.removeItem(at: url) }

        store.completeCurrentWorkout()
        let entryId = store.state.history[0].id
        store.deleteHistoryEntry(id: entryId)
        XCTAssertTrue(store.state.history.isEmpty)
    }
}
