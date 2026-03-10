import Foundation

/// Configuration for streak multiplier thresholds.
public struct StreakMultiplierConfig {
    public let thresholds: [(days: Int, multiplier: Double)]

    /// Default: 7+ days = 1.5×, 30+ days = 2.0×
    public static let `default` = StreakMultiplierConfig(thresholds: [
        (days: 30, multiplier: 2.0),
        (days: 7, multiplier: 1.5),
    ])

    public init(thresholds: [(days: Int, multiplier: Double)]) {
        // Sort descending by days so we match the highest threshold first
        self.thresholds = thresholds.sorted { $0.days > $1.days }
    }
}

/// Tracks daily streaks and computes multipliers.
public struct StreakTracker {
    private let storage: XPStorage
    private let config: StreakMultiplierConfig
    private let dateProvider: () -> Date

    public init(
        storage: XPStorage,
        config: StreakMultiplierConfig = .default,
        dateProvider: @escaping () -> Date = { Date() }
    ) {
        self.storage = storage
        self.config = config
        self.dateProvider = dateProvider
    }

    // MARK: - Date Helpers

    private var todayString: String {
        Self.dateString(from: dateProvider())
    }

    private var yesterdayString: String {
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: dateProvider())!
        return Self.dateString(from: yesterday)
    }

    static func dateString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = .current
        return formatter.string(from: date)
    }

    // MARK: - Public API

    /// Returns the streak count if still active (last goal was today or yesterday), otherwise 0.
    public var activeStreakCount: Int {
        guard let lastDate = storage.streakLastDate else { return 0 }
        if lastDate == todayString || lastDate == yesterdayString {
            return storage.streakCount
        }
        return 0
    }

    /// Current multiplier based on active streak.
    public var currentMultiplier: Double {
        let streak = activeStreakCount
        for threshold in config.thresholds {
            if streak >= threshold.days {
                return threshold.multiplier
            }
        }
        return 1.0
    }

    /// Record that the user completed their daily goal today.
    /// Extends streak if yesterday was the last date, otherwise resets to 1.
    @discardableResult
    public mutating func recordDailyGoal() -> Bool {
        let today = todayString
        guard storage.dailyGoalBonusDate != today else { return false }

        if storage.streakLastDate == yesterdayString {
            storage.streakCount += 1
        } else if storage.streakLastDate != today {
            storage.streakCount = 1
        }
        storage.streakLastDate = today
        storage.dailyGoalBonusDate = today
        return true
    }
}
