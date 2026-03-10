import XCTest
@testable import PracticeXP

final class TierSystemTests: XCTestCase {
    let system = TierSystem.music

    func testLevel1_isBeginner() {
        let tier = system.tier(forLevel: 1)
        XCTAssertEqual(tier.name, "Beginner")
        XCTAssertEqual(tier.icon, "🎵")
    }

    func testLevel10_isPlayer() {
        let tier = system.tier(forLevel: 10)
        XCTAssertEqual(tier.name, "Player")
        XCTAssertEqual(tier.icon, "🎹")
    }

    func testLevel50_isMaestro() {
        let tier = system.tier(forLevel: 50)
        XCTAssertEqual(tier.name, "Maestro")
        XCTAssertEqual(tier.icon, "👑")
    }

    func testLevel100_isMaestro() {
        // Beyond defined tiers should still return Maestro
        let tier = system.tier(forLevel: 100)
        XCTAssertEqual(tier.name, "Maestro")
    }

    func testColorInterpolation_startOfTier() {
        let color = system.color(forLevel: 1)
        XCTAssertEqual(color.r, 0.60, accuracy: 0.01)
        XCTAssertEqual(color.g, 0.60, accuracy: 0.01)
        XCTAssertEqual(color.b, 0.65, accuracy: 0.01)
    }

    func testColorInterpolation_endOfTier() {
        let color = system.color(forLevel: 4)
        XCTAssertEqual(color.r, 0.45, accuracy: 0.01)
        XCTAssertEqual(color.g, 0.45, accuracy: 0.01)
        XCTAssertEqual(color.b, 0.52, accuracy: 0.01)
    }

    func testAllLevelsHaveTiers() {
        for level in 1...100 {
            let tier = system.tier(forLevel: level)
            XCTAssertFalse(tier.name.isEmpty, "Level \(level) should have a tier")
        }
    }

    func testCustomTierSystem() {
        let custom = TierSystem(tiers: [
            Tier(name: "Newbie",  icon: "🌱", startLevel: 1,  endLevel: 10,
                 startColor: RGBColor(r: 0, g: 1, b: 0),
                 endColor:   RGBColor(r: 0, g: 0.5, b: 0)),
            Tier(name: "Expert", icon: "⭐", startLevel: 11, endLevel: Int.max,
                 startColor: RGBColor(r: 1, g: 1, b: 0),
                 endColor:   RGBColor(r: 1, g: 0.5, b: 0)),
        ])
        XCTAssertEqual(custom.tier(forLevel: 5).name, "Newbie")
        XCTAssertEqual(custom.tier(forLevel: 15).name, "Expert")
    }
}
