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
        case .vaping: return 0.5 // ~3.5 pods/week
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
    /// Cigarettes use the classic BMJ estimate (~11 min/cigarette; newer UCL estimates are even higher).
    /// Vaping and pouches focus primarily on active daily time reclaimed plus conservative cardiovascular risk reduction.
    var estimatedLifeMinutesPerUnit: Double {
        switch self {
        case .cigarettes: return 11.0
        case .vaping: return 90.0   // per pod/disposable (~equivalent to ~1 pack active & cardiovascular impact)
        case .pouches: return 3.5   // conservative vascular + active time estimate per pouch
        }
    }

    /// Active minutes spent using/managing the habit per unit (breaks, stepping outside, buying, charging).
    var activeMinutesPerUnit: Double {
        switch self {
        case .cigarettes: return 6.0
        case .vaping: return 45.0
        case .pouches: return 2.0
        }
    }

    /// Lifetime expectancy years associated with quitting (epidemiological adult-quitter benchmark).
    var lifetimeProjectionNote: String {
        switch self {
        case .cigarettes:
            return "Based on BMJ epidemiology (~11 min per cigarette avoided). Large population studies (NEJM / CDC) also show quitting smoking in adulthood can reclaim up to 9–10 years of life expectancy."
        case .vaping:
            return "Combines active daily time reclaimed from vaping sessions with a conservative health-time estimate. Long-term vaping mortality data is still emerging, so treat this as a motivational estimate."
        case .pouches:
            return "Combines active habit time reclaimed with a conservative cardiovascular estimate. Oral nicotine carries lower lung risk than smoking, while quitting still reduces heart rate and blood pressure load."
        }
    }
}

// MARK: - Craving Log

enum CravingTrigger: String, CaseIterable, Codable, Identifiable {
    case stress = "Stress"
    case afterMeal = "After a Meal"
    case morning = "Morning Routine"
    case boredom = "Boredom"
    case social = "Social / Out"
    case driving = "Driving"
    case coffee = "Coffee / Drink"
    case other = "Other"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .stress: return "bolt.heart.fill"
        case .afterMeal: return "fork.knife"
        case .morning: return "sunrise.fill"
        case .boredom: return "hourglass"
        case .social: return "person.2.fill"
        case .driving: return "car.fill"
        case .coffee: return "cup.and.saucer.fill"
        case .other: return "sparkles"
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

// MARK: - Greenhouse Harvest Record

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

    // Plant tracking (plantStartDate lets user harvest and start a new plant without losing quit streak)
    var activePlantID: PlantSpeciesID = .sunflower
    var plantStartDate: Date = Date()
    var harvestedPlants: [HarvestedPlant] = []

    // Reward goal
    var rewardTitle: String = "Weekend Getaway"
    var rewardCost: Double = 250.0

    // History
    var cravingsDefeated: [CravingEntry] = []
    var bestStreakSeconds: TimeInterval = 0
    var totalAttempts: Int = 1

    // Optional preview offset (days) so user can inspect future plant stages & facts
    var previewDayOffset: Double = 0
}

// MARK: - Computed Metrics Snapshot

struct QuitStats {
    let elapsedSeconds: TimeInterval
    let elapsedDaysExact: Double
    let wholeDays: Int
    let hoursRemainder: Int
    let minutesRemainder: Int
    let secondsRemainder: Int

    let unitsAvoided: Double
    let moneySaved: Double
    let dailySpend: Double
    let lifeMinutesReclaimed: Double
    let activeMinutesReclaimed: Double

    /// Projected life years reclaimed over 10 smoke-free years at previous usage rate.
    let tenYearLifeYearsProjected: Double
    /// Projected life years reclaimed over 1 smoke-free year at previous usage rate.
    let oneYearLifeDaysProjected: Double

    static func compute(profile: UserProfile, now: Date) -> QuitStats {
        let rawElapsed = max(0, now.timeIntervalSince(profile.quitDate))
        let elapsed = rawElapsed + max(0, profile.previewDayOffset) * 86_400
        let daysExact = elapsed / 86_400

        let totalSec = Int(elapsed)
        let d = totalSec / 86_400
        let h = (totalSec % 86_400) / 3_600
        let m = (totalSec % 3_600) / 60
        let s = totalSec % 60

        let unitsAvoided = daysExact * max(0, profile.dailyUnits)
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
            wholeDays: d,
            hoursRemainder: h,
            minutesRemainder: m,
            secondsRemainder: s,
            unitsAvoided: unitsAvoided,
            moneySaved: moneySaved,
            dailySpend: dailySpend,
            lifeMinutesReclaimed: lifeMinutes,
            activeMinutesReclaimed: activeMinutes,
            tenYearLifeYearsProjected: tenYearYears,
            oneYearLifeDaysProjected: oneYearDays
        )
    }

    static func formatReclaimedDuration(minutes: Double) -> String {
        if minutes < 60 {
            return "\(Int(minutes.rounded()))m"
        }
        let totalHours = minutes / 60.0
        if totalHours < 24 {
            let h = Int(totalHours)
            let m = Int((minutes - Double(h * 60)).rounded())
            return m > 0 ? "\(h)h \(m)m" : "\(h)h"
        }
        let totalDays = totalHours / 24.0
        if totalDays < 365 {
            let d = Int(totalDays)
            let h = Int((totalHours - Double(d * 24)).rounded())
            return h > 0 ? "\(d)d \(h)h" : "\(d) days"
        }
        let years = totalDays / 365.25
        return String(format: "%.2f yrs", years)
    }
}
