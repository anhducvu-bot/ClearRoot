import Foundation
import Combine

final class QuitStore: ObservableObject {
    private static let storageKey = "clearroot.user.profile.v1"

    @Published var profile: UserProfile {
        didSet {
            save()
        }
    }

    @Published var now: Date = Date()

    private var timerCancellable: AnyCancellable?

    init() {
        if let data = UserDefaults.standard.data(forKey: Self.storageKey),
           let decoded = try? JSONDecoder().decode(UserProfile.self, from: data) {
            self.profile = decoded
        } else {
            self.profile = UserProfile()
        }
        startClock()
    }

    private func startClock() {
        timerCancellable = Timer.publish(every: 1.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] date in
                self?.now = date
            }
    }

    private func save() {
        if let encoded = try? JSONEncoder().encode(profile) {
            UserDefaults.standard.set(encoded, forKey: Self.storageKey)
        }
    }

    // MARK: - Derived State

    var stats: QuitStats {
        QuitStats.compute(profile: profile, now: now)
    }

    var activePlant: PlantSpecies {
        PlantCatalog.species(for: profile.activePlantID)
    }

    /// Real days elapsed for the currently planted crop (including preview offset if enabled).
    var activePlantDays: Double {
        let raw = max(0, now.timeIntervalSince(profile.plantStartDate)) / 86_400.0
        return raw + max(0, profile.previewDayOffset)
    }

    var currentPlantStage: PlantStage {
        activePlant.stage(forPlantDay: activePlantDays)
    }

    var currentPlantProgress: Double {
        activePlant.progress(forPlantDay: activePlantDays)
    }

    var isPlantHarvestReady: Bool {
        activePlant.isHarvestReady(forPlantDay: activePlantDays)
    }

    var todayBodyCard: DailyBodyCard {
        BodyRenewalData.card(forDay: stats.wholeDays)
    }

    /// Sky clarity transitions smoothly from hazy (0.0) on Day 0 to crisp clear sky (1.0) by Day 7.
    var airClarity: Double {
        min(1.0, max(0.0, stats.elapsedDaysExact / 7.0))
    }

    // MARK: - Actions

    func completeOnboarding(
        nicotineType: NicotineType,
        dailyUnits: Double,
        unitsPerPackage: Double,
        costPerPackage: Double,
        quitDate: Date,
        plantID: PlantSpeciesID,
        rewardTitle: String,
        rewardCost: Double
    ) {
        var updated = profile
        updated.hasCompletedOnboarding = true
        updated.nicotineType = nicotineType
        updated.dailyUnits = max(0.1, dailyUnits)
        updated.unitsPerPackage = max(1, unitsPerPackage)
        updated.costPerPackage = max(0, costPerPackage)
        updated.quitDate = quitDate
        updated.activePlantID = plantID
        updated.plantStartDate = quitDate
        updated.rewardTitle = rewardTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Personal Reward" : rewardTitle
        updated.rewardCost = max(1, rewardCost)
        updated.previewDayOffset = 0
        profile = updated
    }

    func logCravingDefeated(trigger: CravingTrigger, durationSeconds: Int) {
        let entry = CravingEntry(trigger: trigger, durationSeconds: durationSeconds)
        profile.cravingsDefeated.insert(entry, at: 0)
    }

    func switchPlant(to speciesID: PlantSpeciesID, resetPlantClock: Bool) {
        profile.activePlantID = speciesID
        if resetPlantClock {
            profile.plantStartDate = Date()
        }
    }

    func harvestCurrentPlant(nextSpeciesID: PlantSpeciesID) {
        let record = HarvestedPlant(
            speciesID: profile.activePlantID,
            harvestedDate: Date(),
            quitDayAtHarvest: stats.wholeDays
        )
        profile.harvestedPlants.insert(record, at: 0)
        profile.activePlantID = nextSpeciesID
        profile.plantStartDate = Date()
    }

    func recordFreshStart() {
        let currentElapsed = max(0, Date().timeIntervalSince(profile.quitDate))
        profile.bestStreakSeconds = max(profile.bestStreakSeconds, currentElapsed)
        profile.totalAttempts += 1
        let resetDate = Date()
        profile.quitDate = resetDate
        profile.plantStartDate = resetDate
        profile.previewDayOffset = 0
    }
}
