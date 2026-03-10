/// Protocol for persisting XP state. Consumers inject their own implementation
/// (UserDefaults, Core Data, iCloud, etc.).
public protocol XPStorage: AnyObject {
    var totalXP: Int { get set }
    var streakCount: Int { get set }
    var streakLastDate: String? { get set }
    var dailyGoalBonusDate: String? { get set }
    var claimedMilestoneIDs: [String] { get set }
}

/// Simple in-memory storage for testing and prototyping.
public final class InMemoryXPStorage: XPStorage {
    public var totalXP: Int = 0
    public var streakCount: Int = 0
    public var streakLastDate: String? = nil
    public var dailyGoalBonusDate: String? = nil
    public var claimedMilestoneIDs: [String] = []

    public init() {}
}
