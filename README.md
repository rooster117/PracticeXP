# PracticeXP

A drop-in Swift package for adding XP, leveling, streaks, and tier progression to educational and practice apps.

Built from the XP engine powering [Notevision](https://apps.apple.com/us/app/notevision-sight-reading/id874386416) — a piano sight-reading trainer with 1M+ downloads and 10+ years on the App Store.

![Swift 5.9+](https://img.shields.io/badge/Swift-5.9+-orange)
![Platforms](https://img.shields.io/badge/Platforms-iOS%20%7C%20macOS%20%7C%20tvOS%20%7C%20watchOS-blue)
![License](https://img.shields.io/badge/License-MIT-green)
[![Built with PracticeXP](assets/built-with-practicexp.svg)](BUILT_WITH.md)

## Features

- **XP Calculation** — Base XP from activity count, accuracy bonuses, speed bonuses
- **Leveling Curve** — Configurable progression (default: `100 × n^1.3`)
- **Streak Tracking** — Daily streaks with lapse detection and configurable multipliers
- **Tier System** — Named tiers with icons and interpolated RGB colors
- **Milestone Bonuses** — One-time rewards for achievements (first 3-star, etc.)
- **Daily Goal Bonus** — Once-per-day XP award with streak integration
- **Protocol-Based Storage** — Bring your own persistence (UserDefaults, Core Data, CloudKit, etc.)
- **No UIKit Dependency** — Pure Swift, works on all Apple platforms
- **56 Unit Tests** — Comprehensive coverage out of the box

## Installation

### Swift Package Manager

Add to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/rooster117/PracticeXP.git", from: "1.0.0")
]
```

Or in Xcode: **File → Add Package Dependencies** → paste the repo URL.

## Quick Start

```swift
import PracticeXP

// 1. Create storage (use InMemoryXPStorage for testing, or implement XPStorage for persistence)
let storage = InMemoryXPStorage()
let engine = XPEngine(storage: storage)

// 2. Award XP for a practice round
let result = engine.awardRoundXP(noteCount: 50, accuracy: 95.0, timePerNote: 0.8)
print(result.totalXP)       // 55 (50 base + 5 accuracy bonus)
print(result.didLevelUp)    // false

// 3. Check level and tier
print(engine.currentLevel)  // 1
print(engine.tierName)      // "Beginner"
print(engine.tierIcon)      // "🎵"

// 4. Award a milestone bonus
engine.awardMilestoneBonus(milestoneID: "lesson_intro", earnedStars: 3)  // +50 XP

// 5. Daily goal with streak
engine.awardDailyGoalBonus(goalAmount: 50)
print(engine.activeStreakCount)  // 1
```

## Persistence

PracticeXP doesn't assume how you store data. Implement the `XPStorage` protocol:

```swift
public protocol XPStorage: AnyObject {
    var totalXP: Int { get set }
    var streakCount: Int { get set }
    var streakLastDate: String? { get set }
    var dailyGoalBonusDate: String? { get set }
    var claimedMilestoneIDs: [String] { get set }
}
```

### UserDefaults Example

```swift
final class UserDefaultsXPStorage: XPStorage {
    private let defaults = UserDefaults.standard
    
    var totalXP: Int {
        get { defaults.integer(forKey: "xp.totalXP") }
        set { defaults.set(newValue, forKey: "xp.totalXP") }
    }
    
    var streakCount: Int {
        get { defaults.integer(forKey: "xp.streakCount") }
        set { defaults.set(newValue, forKey: "xp.streakCount") }
    }
    
    var streakLastDate: String? {
        get { defaults.string(forKey: "xp.streakLastDate") }
        set { defaults.set(newValue, forKey: "xp.streakLastDate") }
    }
    
    var dailyGoalBonusDate: String? {
        get { defaults.string(forKey: "xp.dailyGoalBonusDate") }
        set { defaults.set(newValue, forKey: "xp.dailyGoalBonusDate") }
    }
    
    var claimedMilestoneIDs: [String] {
        get {
            guard let data = defaults.data(forKey: "xp.claimedMilestoneIDs"),
                  let ids = try? JSONDecoder().decode([String].self, from: data) else { return [] }
            return ids
        }
        set {
            if let data = try? JSONEncoder().encode(newValue) {
                defaults.set(data, forKey: "xp.claimedMilestoneIDs")
            }
        }
    }
}
```

## Configuration

### Custom Leveling Curve

```swift
// Gentler curve for younger learners
let gentleCurve = PowerCurve(coefficient: 50.0, exponent: 1.1)
let engine = XPEngine(storage: storage, curve: gentleCurve)

// Or implement your own
struct LinearCurve: LevelingCurve {
    func xpForStep(_ n: Int) -> Int { return 100 }  // 100 XP per level, always
}
```

### Custom Streak Multipliers

```swift
let config = StreakMultiplierConfig(thresholds: [
    (days: 3, multiplier: 1.25),   // 3-day streak: 1.25×
    (days: 14, multiplier: 1.5),   // 2-week streak: 1.5×
    (days: 60, multiplier: 3.0),   // 60-day streak: 3×
])
let engine = XPEngine(storage: storage, streakConfig: config)
```

### Custom Tiers

```swift
let languageTiers = TierSystem(tiers: [
    Tier(name: "Novice",       icon: "📖", startLevel: 1,  endLevel: 9,
         startColor: RGBColor(r: 0.5, g: 0.5, b: 0.5),
         endColor:   RGBColor(r: 0.4, g: 0.4, b: 0.4)),
    Tier(name: "Conversant",   icon: "💬", startLevel: 10, endLevel: 24,
         startColor: RGBColor(r: 0.2, g: 0.6, b: 0.9),
         endColor:   RGBColor(r: 0.1, g: 0.4, b: 0.7)),
    Tier(name: "Fluent",       icon: "🌍", startLevel: 25, endLevel: Int.max,
         startColor: RGBColor(r: 0.9, g: 0.7, b: 0.1),
         endColor:   RGBColor(r: 0.8, g: 0.5, b: 0.1)),
])
let engine = XPEngine(storage: storage, tierSystem: languageTiers)
```

### Custom Speed Bonuses

```swift
let config = SpeedBonusConfig(tiers: [
    (maxTime: 1.0, bonusFraction: 0.50),   // Under 1s: +50%
    (maxTime: 3.0, bonusFraction: 0.10),   // Under 3s: +10%
])
let engine = XPEngine(storage: storage, speedBonusConfig: config)
```

## Use Cases

PracticeXP works for any app where users repeat exercises and you want to make progress feel rewarding:

- 🎹 **Music practice** — sight reading, ear training, rhythm exercises
- 🔤 **Language learning** — vocabulary drills, grammar practice
- ➗ **Math training** — mental math, equation solving
- ⌨️ **Typing trainers** — WPM improvement, accuracy tracking
- 🧠 **Flashcard apps** — spaced repetition with gamification

## Credits

Extracted from [Notevision](https://apps.apple.com/us/app/notevision-sight-reading/id874386416) by [Ryan Newsome](https://github.com/rooster117) — a piano sight-reading app with over 1 million downloads.

## License

MIT — see [LICENSE](LICENSE) for details.
