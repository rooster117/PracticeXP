import XCTest
@testable import PracticeXP

final class StreakTrackerTests: XCTestCase {
    private var storage: InMemoryXPStorage!
    private var now: Date!

    override func setUp() {
        super.setUp()
        storage = InMemoryXPStorage()
        now = Date()
    }

    private func makeTracker(
        config: StreakMultiplierConfig = .default
    ) -> StreakTracker {
        StreakTracker(storage: storage, config: config, dateProvider: { self.now })
    }

    private func dateString(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }

    func testDefaultMultiplierIs1x() {
        let tracker = makeTracker()
        XCTAssertEqual(tracker.currentMultiplier, 1.0)
    }

    func testActiveStreakCount_zeroWhenNoHistory() {
        let tracker = makeTracker()
        XCTAssertEqual(tracker.activeStreakCount, 0)
    }

    func testRecordDailyGoal_startsStreak() {
        var tracker = makeTracker()
        let awarded = tracker.recordDailyGoal()
        XCTAssertTrue(awarded)
        XCTAssertEqual(storage.streakCount, 1)
    }

    func testRecordDailyGoal_notAwardedTwiceSameDay() {
        var tracker = makeTracker()
        _ = tracker.recordDailyGoal()
        let second = tracker.recordDailyGoal()
        XCTAssertFalse(second)
        XCTAssertEqual(storage.streakCount, 1)
    }

    func testStreakExtends_nextDay() {
        var tracker = makeTracker()
        _ = tracker.recordDailyGoal()

        // Advance to tomorrow
        now = Calendar.current.date(byAdding: .day, value: 1, to: now)!
        tracker = makeTracker()
        _ = tracker.recordDailyGoal()
        XCTAssertEqual(storage.streakCount, 2)
    }

    func testStreakResets_afterGap() {
        var tracker = makeTracker()
        _ = tracker.recordDailyGoal()

        // Skip 2 days
        now = Calendar.current.date(byAdding: .day, value: 3, to: now)!
        tracker = makeTracker()
        _ = tracker.recordDailyGoal()
        XCTAssertEqual(storage.streakCount, 1)
    }

    func testActiveStreakCount_lapsedAfterTwoDays() {
        storage.streakCount = 10
        let threeDaysAgo = Calendar.current.date(byAdding: .day, value: -3, to: now)!
        storage.streakLastDate = dateString(threeDaysAgo)

        let tracker = makeTracker()
        XCTAssertEqual(tracker.activeStreakCount, 0)
    }

    func testActiveStreakCount_validYesterday() {
        storage.streakCount = 5
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: now)!
        storage.streakLastDate = dateString(yesterday)

        let tracker = makeTracker()
        XCTAssertEqual(tracker.activeStreakCount, 5)
    }

    func testMultiplier_below7Is1x() {
        storage.streakCount = 6
        storage.streakLastDate = dateString(now)
        let tracker = makeTracker()
        XCTAssertEqual(tracker.currentMultiplier, 1.0)
    }

    func testMultiplier_7Is1_5x() {
        storage.streakCount = 7
        storage.streakLastDate = dateString(now)
        let tracker = makeTracker()
        XCTAssertEqual(tracker.currentMultiplier, 1.5)
    }

    func testMultiplier_30Is2x() {
        storage.streakCount = 30
        storage.streakLastDate = dateString(now)
        let tracker = makeTracker()
        XCTAssertEqual(tracker.currentMultiplier, 2.0)
    }

    func testCustomMultiplierConfig() {
        let config = StreakMultiplierConfig(thresholds: [
            (days: 3, multiplier: 1.25),
            (days: 10, multiplier: 1.75),
        ])
        storage.streakCount = 5
        storage.streakLastDate = dateString(now)
        let tracker = makeTracker(config: config)
        XCTAssertEqual(tracker.currentMultiplier, 1.25)
    }
}
