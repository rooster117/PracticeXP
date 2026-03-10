import Foundation

/// Protocol for defining how XP maps to levels. Implement your own for custom progression.
public protocol LevelingCurve {
    /// XP required for a single level step (from level `n` to `n+1`).
    func xpForStep(_ n: Int) -> Int
}

public extension LevelingCurve {
    /// Cumulative XP required to reach a given level (from level 1).
    func cumulativeXP(forLevel level: Int) -> Int {
        guard level >= 2 else { return 0 }
        var total = 0
        for n in 1..<level {
            total += xpForStep(n)
        }
        return total
    }

    /// Derive level from an arbitrary XP amount.
    func level(fromXP xp: Int) -> Int {
        var level = 1
        while cumulativeXP(forLevel: level + 1) <= xp {
            level += 1
        }
        return level
    }

    /// Progress within the current level: (earned, required).
    func progress(forXP xp: Int) -> (current: Int, required: Int) {
        let level = level(fromXP: xp)
        let xpForCurrent = cumulativeXP(forLevel: level)
        let xpForNext = cumulativeXP(forLevel: level + 1)
        return (current: xp - xpForCurrent, required: xpForNext - xpForCurrent)
    }

    /// Fraction (0...1) of progress within the current level.
    func progressFraction(forXP xp: Int) -> Double {
        let p = progress(forXP: xp)
        guard p.required > 0 else { return 1.0 }
        return Double(p.current) / Double(p.required)
    }
}

/// Default leveling curve: each step costs `coefficient × n^exponent` XP.
/// Default: 100 × n^1.3 (Notevision's curve).
public struct PowerCurve: LevelingCurve {
    public let coefficient: Double
    public let exponent: Double

    public init(coefficient: Double = 100.0, exponent: Double = 1.3) {
        self.coefficient = coefficient
        self.exponent = exponent
    }

    public func xpForStep(_ n: Int) -> Int {
        Int(round(coefficient * pow(Double(n), exponent)))
    }
}
