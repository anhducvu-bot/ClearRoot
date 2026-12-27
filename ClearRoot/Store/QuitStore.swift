import Foundation
import Combine

final class QuitStore: ObservableObject {
    private static let storageKey = "clearroot.user.profile.v3"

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

    /// Effective clean days driving the 7-chapter Progressive Pixel Garden (pausing 1 day per quick slip).
    var effectiveGardenDays: Double {
        max(0, stats.elapsedDaysExact - Double(profile.slipHistory.count))
    }

    var currentChapter: GardenChapter {
        GardenCatalog.currentChapter(forEffectiveDays: effectiveGardenDays)
    }

    var currentChapterProgress: Double {
        GardenCatalog.progress(of: currentChapter, forEffectiveDays: effectiveGardenDays)
    }

    var completedChapterCount: Int {
        GardenCatalog.completedCount(forEffectiveDays: effectiveGardenDays)
    }

    func progress(for chapter: GardenChapter) -> Double {
        GardenCatalog.progress(of: chapter, forEffectiveDays: effectiveGardenDays)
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
        updated.rewardTitle = rewardTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Weekend Trip" : rewardTitle
        updated.rewardCost = max(1, rewardCost)
        updated.previewDayOffset = 0
        updated.wiltedUntil = nil
        updated.lastNicotineIntakeDate = nil
        updated.slipHistory = []
        updated.checkedInDayIndices = []
        profile = updated
    }

    /// Daily clean check-in ("CLEAN TODAY") or garden revival after a slip.
    func checkInCleanToday() {
        let dayIdx = stats.wholeDays
        if isWilted || profile.wiltedUntil != nil {
            profile.wiltedUntil = nil
            profile.checkedInDayIndices.insert(dayIdx)
            triggerCelebration(message: "GARDEN REVIVED · BACK ON TRACK!")
        } else {
            profile.checkedInDayIndices.insert(dayIdx)
            triggerCelebration(message: "+1 CLEAN DAY · DAY \(dayIdx) LOCKED!")
        }
    }

    /// Option A: Quick Slip (1 cig / few puffs) -> resets 72h blood nicotine clock + wilts active plant 24h instead of erasing garden.
    func logQuickSlip(trigger: CravingTrigger) {
        let virtualNow = now.addingTimeInterval(max(0, profile.previewDayOffset) * 86_400)
        let entry = SlipEntry(date: virtualNow, quitDayIndex: stats.wholeDays, trigger: trigger)
        profile.slipHistory.insert(entry, at: 0)
        profile.lastNicotineIntakeDate = virtualNow
        profile.wiltedUntil = virtualNow.addingTimeInterval(86_400)
        showToast("SLIP LOGGED · 24H TO REVIVE")
    }

    /// Option B: Full Relapse -> archives best streak, increments attempt #, starts a new garden clean at Day 0.
    func recordFullRelapseReset() {
        let currentElapsed = max(0, stats.elapsedSeconds)
        profile.bestStreakSeconds = max(profile.bestStreakSeconds, currentElapsed)
        profile.totalAttempts += 1
        let resetDate = Date()
        profile.quitDate = resetDate
        profile.wiltedUntil = nil
        profile.lastNicotineIntakeDate = nil
        profile.slipHistory = []
        profile.checkedInDayIndices = []
        profile.previewDayOffset = 0
        showToast("NEW GARDEN · ATTEMPT #\(profile.totalAttempts)")
    }

    func logCravingDefeated(trigger: CravingTrigger, durationSeconds: Int) {
        let entry = CravingEntry(trigger: trigger, durationSeconds: durationSeconds)
        profile.cravingsDefeated.insert(entry, at: 0)
        triggerCelebration(message: "CRAVING DEFEATED · +1 WIN!")
    }
}
