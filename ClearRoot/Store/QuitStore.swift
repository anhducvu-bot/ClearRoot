import Foundation
import Combine

final class QuitStore: ObservableObject {
    private static let storageKey = "clearroot.user.profile.v2"

    @Published var profile: UserProfile {
        didSet {
            save()
        }
    }

    @Published var now: Date = Date()

    /// Incremented whenever the user earns a dopamine celebration (clean check-in, revive, or craving beaten).
    @Published var fireworksBurstID: Int = 0
    @Published var toastMessage: String? = nil

    private var timerCancellable: AnyCancellable?
    private var toastClearWorkItem: DispatchWorkItem?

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

    /// Real days elapsed for the currently planted crop, pausing 1 day per quick slip.
    var activePlantDays: Double {
        let raw = max(0, now.timeIntervalSince(profile.plantStartDate)) / 86_400.0
        let adjusted = raw + max(0, profile.previewDayOffset) - Double(profile.slipHistory.count)
        return max(0, adjusted)
    }

    var currentPlantStage: PlantStage {
        activePlant.stage(forPlantDay: activePlantDays)
    }

    var currentPlantProgress: Double {
        activePlant.progress(forPlantDay: activePlantDays)
    }

    var isPlantHarvestReady: Bool {
        activePlant.isHarvestReady(forPlantDay: activePlantDays) && !isWilted
    }

    var isWilted: Bool {
        guard let until = profile.wiltedUntil else { return false }
        let virtualNow = now.addingTimeInterval(max(0, profile.previewDayOffset) * 86_400)
        return virtualNow < until
    }

    var canReviveNow: Bool {
        profile.wiltedUntil != nil
    }

    var isCheckedInToday: Bool {
        profile.checkedInDayIndices.contains(stats.wholeDays) && !isWilted
    }

    var slipDayIndices: Set<Int> {
        Set(profile.slipHistory.map { $0.quitDayIndex })
    }

    var todayBodyCard: DailyBodyCard {
        BodyRenewalData.card(forDay: stats.wholeDays)
    }

    var nextMilestoneSummary: (name: String, remaining: String) {
        if isWilted || stats.detoxHoursElapsed < 72 {
            let rem = max(1, Int((72.0 - stats.detoxHoursElapsed).rounded(.up)))
            return ("0% Nicotine", rem < 24 ? "\(rem)h" : "\(Int(ceil(Double(rem) / 24.0)))d")
        }
        let elapsedHrs = stats.elapsedSeconds / 3_600.0
        for clock in BodyRenewalData.renewalClocks {
            if elapsedHrs < clock.targetHours {
                let rem = max(1, Int((clock.targetHours - elapsedHrs).rounded(.up)))
                let label = rem < 24 ? "\(rem)h" : "\(Int(ceil(Double(rem) / 24.0)))d"
                return (clock.shortTitle, label)
            }
        }
        return ("All Cleared", "100%")
    }

    // MARK: - Actions

    func triggerCelebration(message: String) {
        fireworksBurstID += 1
        showToast(message)
    }

    func showToast(_ message: String) {
        toastClearWorkItem?.cancel()
        toastMessage = message
        let item = DispatchWorkItem { [weak self] in
            self?.toastMessage = nil
        }
        toastClearWorkItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5, execute: item)
    }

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
        updated.rewardTitle = rewardTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Weekend Trip" : rewardTitle
        updated.rewardCost = max(1, rewardCost)
        updated.previewDayOffset = 0
        updated.wiltedUntil = nil
        updated.lastNicotineIntakeDate = nil
        updated.slipHistory = []
        updated.checkedInDayIndices = []
        profile = updated
    }

    /// Daily clean check-in ("CLEAN TODAY") or plant revival after a slip.
    func checkInCleanToday() {
        let dayIdx = stats.wholeDays
        if isWilted || profile.wiltedUntil != nil {
            profile.wiltedUntil = nil
            profile.checkedInDayIndices.insert(dayIdx)
            triggerCelebration(message: "PLANT REVIVED · BACK ON TRACK!")
        } else {
            profile.checkedInDayIndices.insert(dayIdx)
            triggerCelebration(message: "+1 CLEAN DAY · DAY \(dayIdx) LOCKED!")
        }
    }

    /// Option A: Quick Slip (1 cig / few puffs) -> resets 72h blood nicotine clock + wilts plant 24h instead of killing it.
    func logQuickSlip(trigger: CravingTrigger) {
        let virtualNow = now.addingTimeInterval(max(0, profile.previewDayOffset) * 86_400)
        let entry = SlipEntry(date: virtualNow, quitDayIndex: stats.wholeDays, trigger: trigger)
        profile.slipHistory.insert(entry, at: 0)
        profile.lastNicotineIntakeDate = virtualNow
        profile.wiltedUntil = virtualNow.addingTimeInterval(86_400)
        showToast("SLIP LOGGED · 24H TO REVIVE")
    }

    /// Option B: Full Relapse -> archives best streak, increments attempt #, starts fresh at Day 0.
    func recordFullRelapseReset() {
        let currentElapsed = max(0, stats.elapsedSeconds)
        profile.bestStreakSeconds = max(profile.bestStreakSeconds, currentElapsed)
        profile.totalAttempts += 1
        let resetDate = Date()
        profile.quitDate = resetDate
        profile.plantStartDate = resetDate
        profile.wiltedUntil = nil
        profile.lastNicotineIntakeDate = nil
        profile.slipHistory = []
        profile.checkedInDayIndices = []
        profile.previewDayOffset = 0
        showToast("FRESH SEED · ATTEMPT #\(profile.totalAttempts)")
    }

    func logCravingDefeated(trigger: CravingTrigger, durationSeconds: Int) {
        let entry = CravingEntry(trigger: trigger, durationSeconds: durationSeconds)
        profile.cravingsDefeated.insert(entry, at: 0)
        triggerCelebration(message: "CRAVING DEFEATED · +1 WIN!")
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
        triggerCelebration(message: "HARVESTED · NEW SEED PLANTED!")
    }
}
