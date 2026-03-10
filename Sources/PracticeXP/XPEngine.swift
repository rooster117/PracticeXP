import Foundation

/// Configuration for speed bonus tiers.
public struct SpeedBonusConfig {
    public let tiers: [(maxTime: Double, bonusFraction: Double)]

    /// Default: <0.5s = 25%, <1.0s = 10%, <1.5s = 5%
    public static let `default` = SpeedBonusConfig(tiers: [
        (maxTime: 0.5, bonusFraction: 0.25),
        (maxTime: 1.0, bonusFraction: 0.10),
        (maxTime: 1.5, bonusFraction: 0.05),
    ])

    public init(tiers: [(maxTime: Double, bonusFraction: Double)]) {
        // Sort ascending by time so we match the fastest tier first
        self.tiers = tiers.sorted { $0.maxTime < $1.maxTime }
    }
}

/// The main XP engine. Orchestrates XP calculation, leveling, streaks, milestones, and tiers.
///
/// ```swift
/// let storage = InMemoryXPStorage()
/// let engine = XPEngine(storage: storage)
///
/// let result = engine.calculateRoundXP(noteCount: 50, accuracy: 95.0, timePerNote: 0.8)
/// engine.awardRoundXP(noteCount: 50, accuracy: 95.0, timePerNote: 0.8)
///
/// print(engine.currentLevel)     // 2
/// print(engine.tierName)         // "Beginner"
/// ```
public final class XPEngine {
    public let storage: XPStorage
    public let curve: LevelingCurve
    public let tierSystem: TierSystem
    public let speedBonusConfig: SpeedBonusConfig
    public var streakTracker: StreakTracker

    public init(
        storage: XPStorage,
        curve: LevelingCurve = PowerCurve(),
        tierSystem: TierSystem = .music,
        speedBonusConfig: SpeedBonusConfig = .default,
        streakConfig: StreakMultiplierConfig = .default,
        dateProvider: @escaping () -> Date = { Date() }
    ) {
        self.storage = storage
        self.curve = curve
        self.tierSystem = tierSystem
        self.speedBonusConfig = speedBonusConfig
        self.streakTracker = StreakTracker(
            storage: storage,
            config: streakConfig,
            dateProvider: dateProvider
        )
    }

    // MARK: - Level Info

    /// Current level derived from stored totalXP.
    public var currentLevel: Int {
        curve.level(fromXP: storage.totalXP)
    }

    /// Total stored XP.
    public var totalXP: Int {
        get { storage.totalXP }
        set { storage.totalXP = newValue }
    }

    /// Progress within the current level.
    public var levelProgress: (current: Int, required: Int) {
        curve.progress(forXP: storage.totalXP)
    }

    /// Fraction (0...1) of progress within the current level.
    public var levelProgressFraction: Double {
        curve.progressFraction(forXP: storage.totalXP)
    }

    /// XP required to reach a given level (cumulative).
    public func xpForLevel(_ level: Int) -> Int {
        curve.cumulativeXP(forLevel: level)
    }

    // MARK: - Tier Info

    /// Current tier for the user's level.
    public var currentTier: Tier {
        tierSystem.tier(forLevel: currentLevel)
    }

    /// Tier name for the current level.
    public var tierName: String {
        currentTier.name
    }

    /// Icon for the current level.
    public var tierIcon: String {
        currentTier.icon
    }

    /// Interpolated color for the current level.
    public var tierColor: RGBColor {
        tierSystem.color(forLevel: currentLevel)
    }

    // MARK: - Streak Info

    /// Active streak count (0 if lapsed).
    public var activeStreakCount: Int {
        streakTracker.activeStreakCount
    }

    /// Current streak multiplier.
    public var streakMultiplier: Double {
        streakTracker.currentMultiplier
    }

    // MARK: - XP Calculation

    /// Calculate XP for a round without awarding it.
    public func calculateRoundXP(
        noteCount: Int,
        accuracy: Float,
        timePerNote: Float = 0
    ) -> XPResult {
        let baseXP = noteCount

        // Accuracy bonus
        var accuracyBonus = 0
        if accuracy >= 100.0 {
            accuracyBonus = Int(round(Double(baseXP) * 0.25))
        } else if accuracy >= 90.0 {
            accuracyBonus = Int(round(Double(baseXP) * 0.10))
        }

        // Speed bonus
        var speedBonus = 0
        if timePerNote > 0 {
            for tier in speedBonusConfig.tiers {
                if Double(timePerNote) < tier.maxTime {
                    speedBonus = Int(round(Double(baseXP) * tier.bonusFraction))
                    break
                }
            }
        }

        let total = baseXP + accuracyBonus + speedBonus
        let levelBefore = currentLevel
        let xpAfter = storage.totalXP + total
        let levelAfter = curve.level(fromXP: xpAfter)

        return XPResult(
            baseXP: baseXP,
            accuracyBonus: accuracyBonus,
            speedBonus: speedBonus,
            streakMultiplier: 1.0,
            streakBonusXP: 0,
            totalXP: total,
            didLevelUp: levelAfter > levelBefore,
            newLevel: levelAfter
        )
    }

    /// Award round XP and persist.
    @discardableResult
    public func awardRoundXP(
        noteCount: Int,
        accuracy: Float,
        timePerNote: Float = 0
    ) -> XPResult {
        let result = calculateRoundXP(
            noteCount: noteCount,
            accuracy: accuracy,
            timePerNote: timePerNote
        )
        storage.totalXP += result.totalXP
        return result
    }

    // MARK: - Milestone Bonus

    /// Award a one-time milestone bonus (e.g., first 3-star lesson).
    /// Returns true if the bonus was awarded (not previously claimed).
    @discardableResult
    public func awardMilestoneBonus(
        milestoneID: String,
        requiredStars: Int = 3,
        earnedStars: Int,
        bonusXP: Int = 50
    ) -> Bool {
        guard earnedStars >= requiredStars else { return false }
        var claimed = storage.claimedMilestoneIDs
        guard !claimed.contains(milestoneID) else { return false }
        claimed.append(milestoneID)
        storage.claimedMilestoneIDs = claimed
        storage.totalXP += bonusXP
        return true
    }

    // MARK: - Daily Goal Bonus

    /// Award daily goal bonus and update streak. Returns true if bonus was awarded.
    @discardableResult
    public func awardDailyGoalBonus(goalAmount: Int) -> Bool {
        let awarded = streakTracker.recordDailyGoal()
        if awarded {
            storage.totalXP += goalAmount
        }
        return awarded
    }

    // MARK: - Reset

    /// Erase all XP data from storage.
    public func resetAll() {
        storage.totalXP = 0
        storage.streakCount = 0
        storage.streakLastDate = nil
        storage.dailyGoalBonusDate = nil
        storage.claimedMilestoneIDs = []
    }
}
