/// Result of an XP calculation for a single round/session.
public struct XPResult: Equatable, Sendable {
    /// XP earned from the activity itself (e.g., note count).
    public let baseXP: Int

    /// Bonus XP from accuracy performance.
    public let accuracyBonus: Int

    /// Bonus XP from speed performance.
    public let speedBonus: Int

    /// Bonus XP from a milestone (e.g., first 3-star lesson).
    public var milestoneBonus: Int

    /// Bonus XP from completing a daily goal.
    public var dailyGoalBonus: Int

    /// Active streak multiplier applied (1.0 if none).
    public let streakMultiplier: Double

    /// Extra XP awarded from the streak multiplier.
    public let streakBonusXP: Int

    /// Total XP awarded this round (all bonuses included).
    public let totalXP: Int

    /// Whether the user leveled up from this award.
    public let didLevelUp: Bool

    /// The user's level after this award.
    public let newLevel: Int

    public init(
        baseXP: Int,
        accuracyBonus: Int,
        speedBonus: Int = 0,
        milestoneBonus: Int = 0,
        dailyGoalBonus: Int = 0,
        streakMultiplier: Double = 1.0,
        streakBonusXP: Int = 0,
        totalXP: Int,
        didLevelUp: Bool,
        newLevel: Int
    ) {
        self.baseXP = baseXP
        self.accuracyBonus = accuracyBonus
        self.speedBonus = speedBonus
        self.milestoneBonus = milestoneBonus
        self.dailyGoalBonus = dailyGoalBonus
        self.streakMultiplier = streakMultiplier
        self.streakBonusXP = streakBonusXP
        self.totalXP = totalXP
        self.didLevelUp = didLevelUp
        self.newLevel = newLevel
    }
}
