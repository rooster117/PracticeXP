/// RGB color as a simple tuple — no UIKit dependency.
public struct RGBColor: Equatable, Sendable {
    public let r: Double
    public let g: Double
    public let b: Double

    public init(r: Double, g: Double, b: Double) {
        self.r = r
        self.g = g
        self.b = b
    }
}

/// A named tier with a level range, icon, and gradient colors.
public struct Tier: Sendable {
    public let name: String
    public let icon: String
    public let startLevel: Int
    public let endLevel: Int  // inclusive; use Int.max for the final tier
    public let startColor: RGBColor
    public let endColor: RGBColor

    public init(
        name: String,
        icon: String,
        startLevel: Int,
        endLevel: Int,
        startColor: RGBColor,
        endColor: RGBColor
    ) {
        self.name = name
        self.icon = icon
        self.startLevel = startLevel
        self.endLevel = endLevel
        self.startColor = startColor
        self.endColor = endColor
    }
}

/// System for mapping levels to named tiers with interpolated colors.
public struct TierSystem {
    public let tiers: [Tier]

    public init(tiers: [Tier]) {
        self.tiers = tiers
    }

    /// Default music-themed tiers (from Notevision).
    public static let music = TierSystem(tiers: [
        Tier(name: "Beginner",   icon: "🎵", startLevel: 1,  endLevel: 4,
             startColor: RGBColor(r: 0.60, g: 0.60, b: 0.65),
             endColor:   RGBColor(r: 0.45, g: 0.45, b: 0.52)),
        Tier(name: "Apprentice", icon: "🎶", startLevel: 5,  endLevel: 9,
             startColor: RGBColor(r: 0.30, g: 0.75, b: 0.45),
             endColor:   RGBColor(r: 0.15, g: 0.60, b: 0.35)),
        Tier(name: "Player",     icon: "🎹", startLevel: 10, endLevel: 14,
             startColor: RGBColor(r: 0.25, g: 0.55, b: 0.90),
             endColor:   RGBColor(r: 0.15, g: 0.38, b: 0.78)),
        Tier(name: "Musician",   icon: "🎼", startLevel: 15, endLevel: 24,
             startColor: RGBColor(r: 0.58, g: 0.30, b: 0.85),
             endColor:   RGBColor(r: 0.42, g: 0.18, b: 0.72)),
        Tier(name: "Performer",  icon: "🎻", startLevel: 25, endLevel: 34,
             startColor: RGBColor(r: 0.90, g: 0.75, b: 0.20),
             endColor:   RGBColor(r: 0.82, g: 0.58, b: 0.10)),
        Tier(name: "Virtuoso",   icon: "🏆", startLevel: 35, endLevel: 49,
             startColor: RGBColor(r: 0.95, g: 0.55, b: 0.15),
             endColor:   RGBColor(r: 0.85, g: 0.35, b: 0.10)),
        Tier(name: "Maestro",    icon: "👑", startLevel: 50, endLevel: Int.max,
             startColor: RGBColor(r: 0.80, g: 0.15, b: 0.20),
             endColor:   RGBColor(r: 0.60, g: 0.08, b: 0.12)),
    ])

    /// Returns the tier for a given level.
    public func tier(forLevel level: Int) -> Tier {
        for tier in tiers {
            if level >= tier.startLevel && level <= tier.endLevel {
                return tier
            }
        }
        return tiers.last!
    }

    /// Returns an interpolated color for the given level within its tier.
    public func color(forLevel level: Int) -> RGBColor {
        let t = tier(forLevel: level)
        let range = max(t.endLevel - t.startLevel, 1)
        let progress = Double(min(level - t.startLevel, range)) / Double(range)

        return RGBColor(
            r: t.startColor.r + (t.endColor.r - t.startColor.r) * progress,
            g: t.startColor.g + (t.endColor.g - t.startColor.g) * progress,
            b: t.startColor.b + (t.endColor.b - t.startColor.b) * progress
        )
    }
}
