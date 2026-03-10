import XCTest
@testable import PracticeXP

final class LevelingCurveTests: XCTestCase {
    let curve = PowerCurve()

    func testLevel1RequiresZeroXP() {
        XCTAssertEqual(curve.cumulativeXP(forLevel: 1), 0)
    }

    func testLevel2Requires100XP() {
        XCTAssertEqual(curve.cumulativeXP(forLevel: 2), 100)
    }

    func testLevel3RequiresMoreThanLevel2() {
        XCTAssertGreaterThan(curve.cumulativeXP(forLevel: 3), curve.cumulativeXP(forLevel: 2))
    }

    func testLevelDerivation_atExactBoundary() {
        let xp = curve.cumulativeXP(forLevel: 2)
        XCTAssertEqual(curve.level(fromXP: xp), 2)
    }

    func testLevelDerivation_oneBelowBoundary() {
        let xp = curve.cumulativeXP(forLevel: 2) - 1
        XCTAssertEqual(curve.level(fromXP: xp), 1)
    }

    func testLevelDerivation_oneAboveBoundary() {
        let xp = curve.cumulativeXP(forLevel: 2) + 1
        XCTAssertEqual(curve.level(fromXP: xp), 2)
    }

    func testLevelDerivation_highLevel() {
        let xp = curve.cumulativeXP(forLevel: 20)
        XCTAssertEqual(curve.level(fromXP: xp), 20)
    }

    func testLevelDerivation_zeroXP() {
        XCTAssertEqual(curve.level(fromXP: 0), 1)
    }

    func testCurveIsMonotonicallyIncreasing() {
        for level in 2...50 {
            let xpThis = curve.cumulativeXP(forLevel: level)
            let xpNext = curve.cumulativeXP(forLevel: level + 1)
            XCTAssertGreaterThan(xpNext, xpThis,
                "Level \(level+1) should require more XP than level \(level)")
        }
    }

    func testProgress_midLevel() {
        let xpL2 = curve.cumulativeXP(forLevel: 2)
        let xpL3 = curve.cumulativeXP(forLevel: 3)
        let midXP = xpL2 + (xpL3 - xpL2) / 2
        let progress = curve.progress(forXP: midXP)
        XCTAssertGreaterThan(progress.current, 0)
        XCTAssertGreaterThan(progress.required, 0)
        XCTAssertLessThan(progress.current, progress.required)
    }

    func testProgressFraction_startOfLevel() {
        let xp = curve.cumulativeXP(forLevel: 3)
        let fraction = curve.progressFraction(forXP: xp)
        XCTAssertEqual(fraction, 0.0, accuracy: 0.001)
    }

    func testCustomCurve() {
        let flat = PowerCurve(coefficient: 50.0, exponent: 1.0)
        // Step 1 = 50, Step 2 = 100 → Level 3 = 150
        XCTAssertEqual(flat.xpForStep(1), 50)
        XCTAssertEqual(flat.xpForStep(2), 100)
        XCTAssertEqual(flat.cumulativeXP(forLevel: 3), 150)
    }
}
