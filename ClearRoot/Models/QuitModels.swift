import Foundation

// MARK: - Nicotine Habit Types

enum NicotineType: String, CaseIterable, Codable, Identifiable {
    case cigarettes
    case vaping
    case pouches

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .cigarettes: return "Cigarettes"
        case .vaping: return "Vaping"
        case .pouches: return "Nicotine Pouches"
        }
    }

    var systemImage: String {
        switch self {
        case .cigarettes: return "flame.fill"
        case .vaping: return "cloud.fill"
        case .pouches: return "circle.grid.2x2.fill"
        }
    }

    var unitSingular: String {
        switch self {
        case .cigarettes: return "cigarette"
        case .vaping: return "pod"
        case .pouches: return "pouch"
        }
    }

    var unitPlural: String {
        switch self {
        case .cigarettes: return "cigarettes"
        case .vaping: return "pods"
        case .pouches: return "pouches"
        }
    }

    var packageName: String {
        switch self {
        case .cigarettes: return "pack"
        case .vaping: return "pod / device"
        case .pouches: return "can"
        }
    }

    var defaultUnitsPerPackage: Double {
        switch self {
        case .cigarettes: return 20
        case .vaping: return 1
        case .pouches: return 15
        }
    }

    var defaultDailyUnits: Double {
        switch self {
        case .cigarettes: return 12
        case .vaping: return 0.5
        case .pouches: return 8
        }
    }

    var defaultCostPerPackage: Double {
        switch self {
        case .cigarettes: return 10.50
        case .vaping: return 18.00
        case .pouches: return 6.50
        }
    }

    var dailyInputPrompt: String {
        switch self {
        case .cigarettes: return "Cigarettes per day"
        case .vaping: return "Pods or disposables per week"
        case .pouches: return "Pouches per day"
        }
    }

    /// Research-based estimated minutes of life expectancy reclaimed per unit avoided.
    var estimatedLifeMinutesPerUnit: Double {
        switch self {
        case .cigarettes: return 11.0
        case .vaping: return 90.0
        case .pouches: return 3.5
        }
    }

    var activeMinutesPerUnit: Double {
        switch self {
        case .cigarettes: return 6.0
        case .vaping: return 45.0
        case .pouches: return 2.0
        }
    }

    var lifetimeProjectionNote: String {
        switch self {
        case .cigarettes:
            return "Based on BMJ epidemiology (~11 min per cigarette avoided). Large studies also show quitting smoking in adulthood can reclaim up to 9–10 years of life expectancy."
        case .vaping:
            return "Combines active daily habit time reclaimed with a conservative cardiovascular health-time estimate."
        case .pouches:
            return "Combines active habit time reclaimed with a conservative vascular health estimate."
        }
    }
}

// MARK: - Triggers, Cravings & Honest Slip Logs

enum CravingTrigger: String, CaseIterable, Codable, Identifiable {
    case stress = "Stress"
    case social = "Social"
    case drinks = "Drinks"
    case afterMeal = "After Meal"
    case morning = "Morning"
    case boredom = "Boredom"
    case driving = "Driving"
    case habit = "Habit"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .stress: return "bolt.heart.fill"
        case .social: return "person.2.fill"
        case .drinks: return "cup.and.saucer.fill"
        case .afterMeal: return "fork.knife"
        case .morning: return "sunrise.fill"
        case .boredom: return "hourglass"
        case .driving: return "car.fill"
        case .habit: return "repeat"
        }
    }
}

struct CravingEntry: Codable, Identifiable, Equatable {
    let id: UUID
    let date: Date
    let trigger: CravingTrigger
    let durationSeconds: Int

    init(id: UUID = UUID(), date: Date = Date(), trigger: CravingTrigger, durationSeconds: Int) {
        self.id = id
        self.date = date
        self.trigger = trigger
        self.durationSeconds = durationSeconds
    }
}

struct SlipEntry: Codable, Identifiable, Equatable {
    let id: UUID
    let date: Date
    let quitDayIndex: Int
    let trigger: CravingTrigger

    init(id: UUID = UUID(), date: Date = Date(), quitDayIndex: Int, trigger: CravingTrigger) {
        self.id = id
        self.date = date
        self.quitDayIndex = quitDayIndex
        self.trigger = trigger
    }
}

struct HarvestedPlant: Codable, Identifiable, Equatable {
    let id: UUID
    let speciesID: PlantSpeciesID
    let harvestedDate: Date
    let quitDayAtHarvest: Int

    init(id: UUID = UUID(), speciesID: PlantSpeciesID, harvestedDate: Date = Date(), quitDayAtHarvest: Int) {
        self.id = id
        self.speciesID = speciesID
        self.harvestedDate = harvestedDate
        self.quitDayAtHarvest = quitDayAtHarvest
    }
}

// MARK: - User Profile

struct UserProfile: Codable, Equatable {
    var hasCompletedOnboarding: Bool = false
    var quitDate: Date = Date()
    var nicotineType: NicotineType = .cigarettes
    var dailyUnits: Double = 12.0
    var unitsPerPackage: Double = 20.0
    var costPerPackage: Double = 10.50

    // Botanical state
    var activePlantID: PlantSpeciesID = .oakTree
    var plantStartDate: Date = Date()
    var harvestedPlants: [HarvestedPlant] = []

    // Daily check-in ("CLEAN TODAY") & Honest Slip ("Wilt 24h & Revive") tracking
    var checkedInDayIndices: Set<Int> = []
    var slipHistory: [SlipEntry] = []
    var wiltedUntil: Date? = nil
    var lastNicotineIntakeDate: Date? = nil

    // Reward goal
    var rewardTitle: String = "Weekend Trip"
    var rewardCost: Double = 250.0

    // History
    var cravingsDefeated: [CravingEntry] = []
    var bestStreakSeconds: TimeInterval = 0
    var totalAttempts: Int = 1

    // Optional preview offset (days) so user can inspect future pixel growth & body clocks
    var previewDayOffset: Double = 0
}

// MARK: - Computed Metrics Snapshot

struct QuitStats {
    let elapsedSeconds: TimeInterval
    let elapsedDaysExact: Double
    let wholeDays: Int
    let detoxHoursElapsed: Double

    let unitsAvoided: Double
    let moneySaved: Double
    let dailySpend: Double
    let lifeMinutesReclaimed: Double
    let activeMinutesReclaimed: Double

    let tenYearLifeYearsProjected: Double
    let oneYearLifeDaysProjected: Double

    static func compute(profile: UserProfile, now: Date) -> QuitStats {
        let rawElapsed = max(0, now.timeIntervalSince(profile.quitDate))
        let previewSec = max(0, profile.previewDayOffset) * 86_400
        let elapsed = rawElapsed + previewSec
        let daysExact = elapsed / 86_400
        let wholeDays = Int(elapsed) / 86_400

        // Honest biological detox clock resets if a quick slip occurred
        let detoxStart = profile.lastNicotineIntakeDate ?? profile.quitDate
        let detoxElapsedSec = max(0, now.timeIntervalSince(detoxStart)) + previewSec
        let detoxHours = detoxElapsedSec / 3_600.0

        // Deduct quick slips honestly (1 unit per logged slip)
        let slipPenaltyUnits = Double(profile.slipHistory.count)
        let unitsAvoided = max(0, daysExact * max(0, profile.dailyUnits) - slipPenaltyUnits)

        let safePkgUnits = max(0.1, profile.unitsPerPackage)
        let costPerUnit = max(0, profile.costPerPackage) / safePkgUnits
        let dailySpend = max(0, profile.dailyUnits) * costPerUnit
        let moneySaved = unitsAvoided * costPerUnit

        let lifeMinutes = unitsAvoided * profile.nicotineType.estimatedLifeMinutesPerUnit
        let activeMinutes = unitsAvoided * profile.nicotineType.activeMinutesPerUnit

        let annualLifeMinutes = max(0, profile.dailyUnits) * 365.25 * profile.nicotineType.estimatedLifeMinutesPerUnit
        let oneYearDays = annualLifeMinutes / 1_440.0
        let tenYearYears = (annualLifeMinutes * 10.0) / (1_440.0 * 365.25)

        return QuitStats(
            elapsedSeconds: elapsed,
            elapsedDaysExact: daysExact,
            wholeDays: wholeDays,
            detoxHoursElapsed: detoxHours,
            unitsAvoided: unitsAvoided,
            moneySaved: moneySaved,
            dailySpend: dailySpend,
            lifeMinutesReclaimed: lifeMinutes,
            activeMinutesReclaimed: activeMinutes,
            tenYearLifeYearsProjected: tenYearYears,
            oneYearLifeDaysProjected: oneYearDays
        )
    }

    /// Clean, compact display string for rings ("0m", "6h", "1d", "12d", "1.2y" — no "+1d 0h" clutter).
    static func formatCompactDuration(minutes: Double) -> String {
        if minutes < 60 {
            return "\(Int(minutes.rounded()))m"
        }
        let hrs = minutes / 60.0
        if hrs < 24 {
            return "\(Int(hrs.rounded()))h"
        }
        let days = hrs / 24.0
        if days < 365 {
            return "\(Int(days))d"
        }
        return String(format: "%.1fy", days / 365.25)
    }

    static func formatCompactMoney(_ value: Double) -> String {
        return "$\(Int(value.rounded()))"
    }

    /// Approximate blood nicotine level remaining based on ~2-hour biological half-life.
    var nicotinePercentString: String {
        if detoxHoursElapsed >= 72 { return "0.0%" }
        if detoxHoursElapsed >= 48 { return "2%" }
        if detoxHoursElapsed >= 24 { return "12%" }
        if detoxHoursElapsed >= 8 { return "48%" }
        return "85%"
    }
}
