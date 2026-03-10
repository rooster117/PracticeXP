import XCTest
@testable import PracticeXP

final class XPEngineTests: XCTestCase {
    private var storage: InMemoryXPStorage!
    private var engine: XPEngine!

    override func setUp() {
        super.setUp()
        storage = InMemoryXPStorage()
        engine = XPEngine(storage: storage)
    }

    // MARK: - XP Calculation

    func testCalculateRoundXP_baseOnly() {
        let result = engine.calculateRoundXP(noteCount: 50, accuracy: 80.0)
        XCTAssertEqual(result.baseXP, 50)
        XCTAssertEqual(result.accuracyBonus, 0)
        XCTAssertEqual(result.speedBonus, 0)
        XCTAssertEqual(result.totalXP, 50)
    }

    func testCalculateRoundXP_90PercentAccuracy() {
        let result = engine.calculateRoundXP(noteCount: 50, accuracy: 95.0)
        XCTAssertEqual(result.baseXP, 50)
        XCTAssertEqual(result.accuracyBonus, 5)  // 10% of 50
        XCTAssertEqual(result.totalXP, 55)
    }

    func testCalculateRoundXP_100PercentAccuracy() {
        let result = engine.calculateRoundXP(noteCount: 50, accuracy: 100.0)
        XCTAssertEqual(result.baseXP, 50)
        XCTAssertEqual(result.accuracyBonus, 13)  // 25% of 50, rounded
        XCTAssertEqual(result.totalXP, 63)
    }

    func testCalculateRoundXP_speedBonus_veryFast() {
        let result = engine.calculateRoundXP(noteCount: 50, accuracy: 80.0, timePerNote: 0.3)
        XCTAssertEqual(result.speedBonus, 13)  // 25% of 50
        XCTAssertEqual(result.totalXP, 63)
    }

    func testCalculateRoundXP_speedBonus_fast() {
        let result = engine.calculateRoundXP(noteCount: 50, accuracy: 80.0, timePerNote: 0.8)
        XCTAssertEqual(result.speedBonus, 5)  // 10% of 50
        XCTAssertEqual(result.totalXP, 55)
    }

    func testCalculateRoundXP_speedBonus_moderate() {
        let result = engine.calculateRoundXP(noteCount: 50, accuracy: 80.0, timePerNote: 1.2)
        XCTAssertEqual(result.speedBonus, 3)  // 5% of 50, rounded
        XCTAssertEqual(result.totalXP, 53)
    }

    func testCalculateRoundXP_noSpeedBonus_slow() {
        let result = engine.calculateRoundXP(noteCount: 50, accuracy: 80.0, timePerNote: 2.0)
        XCTAssertEqual(result.speedBonus, 0)
        XCTAssertEqual(result.totalXP, 50)
    }

    func testCalculateRoundXP_detectsLevelUp() {
        storage.totalXP = engine.xpForLevel(2) - 10
        let result = engine.calculateRoundXP(noteCount: 50, accuracy: 80.0)
        XCTAssertTrue(result.didLevelUp)
        XCTAssertEqual(result.newLevel, 2)
    }

    func testCalculateRoundXP_noLevelUp() {
        storage.totalXP = 0
        let result = engine.calculateRoundXP(noteCount: 5, accuracy: 50.0)
        XCTAssertFalse(result.didLevelUp)
        XCTAssertEqual(result.newLevel, 1)
    }

    // MARK: - Award

    func testAwardRoundXP_persistsToTotal() {
        engine.awardRoundXP(noteCount: 50, accuracy: 80.0)
        XCTAssertEqual(storage.totalXP, 50)
    }

    func testAwardRoundXP_accumulates() {
        engine.awardRoundXP(noteCount: 50, accuracy: 80.0)
        engine.awardRoundXP(noteCount: 30, accuracy: 100.0)
        // 50 + 30 + 8 (25% of 30) = 88
        XCTAssertEqual(storage.totalXP, 88)
    }

    // MARK: - Level Info

    func testCurrentLevel_startsAt1() {
        XCTAssertEqual(engine.currentLevel, 1)
    }

    func testCurrentLevel_afterXP() {
        storage.totalXP = engine.xpForLevel(5)
        XCTAssertEqual(engine.currentLevel, 5)
    }

    func testLevelProgress() {
        storage.totalXP = engine.xpForLevel(3) + 50
        let progress = engine.levelProgress
        XCTAssertEqual(progress.current, 50)
        XCTAssertGreaterThan(progress.required, 50)
    }

    // MARK: - Milestone Bonus

    func testMilestoneBonus_firstThreeStar() {
        let awarded = engine.awardMilestoneBonus(
            milestoneID: "lesson_1", earnedStars: 3
        )
        XCTAssertTrue(awarded)
        XCTAssertEqual(storage.totalXP, 50)
    }

    func testMilestoneBonus_duplicateNotAwarded() {
        _ = engine.awardMilestoneBonus(milestoneID: "lesson_1", earnedStars: 3)
        let second = engine.awardMilestoneBonus(
            milestoneID: "lesson_1", earnedStars: 3
        )
        XCTAssertFalse(second)
        XCTAssertEqual(storage.totalXP, 50)
    }

    func testMilestoneBonus_notAwardedForTwoStars() {
        let awarded = engine.awardMilestoneBonus(
            milestoneID: "lesson_1", earnedStars: 2
        )
        XCTAssertFalse(awarded)
        XCTAssertEqual(storage.totalXP, 0)
    }

    func testMilestoneBonus_customAmount() {
        let awarded = engine.awardMilestoneBonus(
            milestoneID: "special", earnedStars: 3, bonusXP: 200
        )
        XCTAssertTrue(awarded)
        XCTAssertEqual(storage.totalXP, 200)
    }

    // MARK: - Daily Goal Bonus

    func testDailyGoalBonus_awarded() {
        let awarded = engine.awardDailyGoalBonus(goalAmount: 50)
        XCTAssertTrue(awarded)
        XCTAssertEqual(storage.totalXP, 50)
    }

    func testDailyGoalBonus_notAwardedTwice() {
        _ = engine.awardDailyGoalBonus(goalAmount: 50)
        let second = engine.awardDailyGoalBonus(goalAmount: 50)
        XCTAssertFalse(second)
        XCTAssertEqual(storage.totalXP, 50)
    }

    // MARK: - Tier Info

    func testTierName_level1() {
        XCTAssertEqual(engine.tierName, "Beginner")
    }

    func testTierIcon_level1() {
        XCTAssertEqual(engine.tierIcon, "🎵")
    }

    func testTier_highLevel() {
        storage.totalXP = engine.xpForLevel(50)
        XCTAssertEqual(engine.tierName, "Maestro")
        XCTAssertEqual(engine.tierIcon, "👑")
    }

    // MARK: - Reset

    func testResetClearsEverything() {
        storage.totalXP = 500
        storage.streakCount = 10
        _ = engine.awardMilestoneBonus(milestoneID: "test", earnedStars: 3)
        engine.resetAll()
        XCTAssertEqual(storage.totalXP, 0)
        XCTAssertEqual(storage.streakCount, 0)
        XCTAssertEqual(engine.currentLevel, 1)
        XCTAssertTrue(storage.claimedMilestoneIDs.isEmpty)
    }
}
