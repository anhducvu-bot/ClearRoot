import SwiftUI

struct ImpactView: View {
    @EnvironmentObject private var store: QuitStore
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    @State private var showingRewardEditor = false
    @State private var showingScienceInfo = false

    private var stats: QuitStats { store.stats }
    private var isRegular: Bool { horizontalSizeClass == .regular }

    private var rewardProgress: Double {
        guard store.profile.rewardCost > 0 else { return 0 }
        return min(1.0, stats.moneySaved / store.profile.rewardCost)
    }

    private var lifeCycleProgress: Double {
        let monthlyTarget = 30.0 * max(1.0, store.profile.dailyUnits) * store.profile.nicotineType.estimatedLifeMinutesPerUnit
        return min(1.0, stats.lifeMinutesReclaimed / max(1.0, monthlyTarget))
    }

    private var triggerBreakdown: [(trigger: CravingTrigger, count: Int)] {
        var counts: [CravingTrigger: Int] = [:]
        for entry in store.profile.cravingsDefeated {
            counts[entry.trigger, default: 0] += 1
        }
        for slip in store.profile.slipHistory {
            counts[slip.trigger, default: 0] += 1
        }
        return counts
            .map { (trigger: $0.key, count: $0.value) }
            .sorted { $0.count > $1.count }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                let cols = isRegular
                    ? [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]
                    : [GridItem(.flexible())]

                LazyVGrid(columns: cols, spacing: 14) {
                    lifeReclaimedCard
                    moneyAndRewardCard
                    projectionStrip
                    cravingTriggersCard
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Impact")
            .sheet(isPresented: $showingRewardEditor) {
                RewardGoalEditorSheet()
                    .environmentObject(store)
            }
            .alert("How Life Time Reclaimed Is Estimated", isPresented: $showingScienceInfo) {
                Button("Got It", role: .cancel) {}
            } message: {
                Text(store.profile.nicotineType.lifetimeProjectionNote)
            }
        }
    }

    // MARK: - Life Time Reclaimed

    private var lifeReclaimedCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("LIFE_RECLAIMED")
                    .font(.system(.caption, design: .monospaced).weight(.bold))
                    .foregroundStyle(CRTheme.sky)
                Spacer()
                Button {
                    showingScienceInfo = true
                } label: {
                    Image(systemName: "info.circle")
                        .foregroundStyle(.secondary)
                }
            }

            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(QuitStats.formatCompactDuration(minutes: stats.lifeMinutesReclaimed))
                    .font(.system(size: 34, weight: .bold, design: .monospaced))
                    .monospacedDigit()
                Text("estimated")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            PixelSegmentedMeter(progress: lifeCycleProgress, color: CRTheme.sky, segments: 16)

            Text("Staying clean 10 years projects +\(String(format: "%.1f", stats.tenYearLifeYearsProjected)) years of life expectancy reclaimed.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            HStack {
                Text("\(store.profile.nicotineType.unitPlural.uppercased())_SKIPPED")
                    .font(.system(.caption2, design: .monospaced))
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(Int(stats.unitsAvoided.rounded(.down)))")
                    .font(.system(.caption, design: .monospaced).weight(.bold))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(.tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    // MARK: - Money Saved & Reward

    private var moneyAndRewardCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("SAVED_CASH")
                    .font(.system(.caption, design: .monospaced).weight(.bold))
                    .foregroundStyle(CRTheme.amber)
                Spacer()
                Button("Edit Goal") {
                    showingRewardEditor = true
                }
                .font(.caption.weight(.semibold))
            }

            HStack(alignment: .firstTextBaseline) {
                Text(QuitStats.formatCompactMoney(stats.moneySaved))
                    .font(.system(size: 34, weight: .bold, design: .monospaced))
                    .monospacedDigit()
                Spacer()
                Text(String(format: "$%.2f / day", stats.dailySpend))
                    .font(.system(.caption, design: .monospaced))
                    .foregroundStyle(.secondary)
            }

            PixelSegmentedMeter(progress: rewardProgress, color: CRTheme.amber, segments: 16)

            HStack {
                Text("Goal · \(store.profile.rewardTitle) ($\(Int(store.profile.rewardCost)))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(Int((rewardProgress * 100).rounded()))%")
                    .font(.system(.caption, design: .monospaced).weight(.bold))
                    .foregroundStyle(CRTheme.amber)
            }

            HStack {
                Text("CRAVINGS_BEATEN")
                    .font(.system(.caption2, design: .monospaced))
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(store.profile.cravingsDefeated.count)")
                    .font(.system(.caption, design: .monospaced).weight(.bold))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(.tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    // MARK: - Projections

    private var projectionStrip: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("PROJECTED_SAVINGS")
                .font(.system(.caption, design: .monospaced).weight(.bold))
                .foregroundStyle(.secondary)

            HStack(spacing: 8) {
                projBox(label: "30D", amount: stats.dailySpend * 30)
                projBox(label: "90D", amount: stats.dailySpend * 90)
                projBox(label: "1YR", amount: stats.dailySpend * 365)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func projBox(label: String, amount: Double) -> some View {
        VStack(spacing: 4) {
            Text(QuitStats.formatCompactMoney(amount))
                .font(.system(.headline, design: .monospaced).weight(.bold))
            Text(label)
                .font(.system(.caption2, design: .monospaced))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color(.tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    // MARK: - Trigger Map

    private var cravingTriggersCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("TRIGGER_MAP")
                    .font(.system(.caption, design: .monospaced).weight(.bold))
                    .foregroundStyle(CRTheme.emerald)
                Spacer()
                Text("\(store.profile.cravingsDefeated.count) wins · \(store.profile.slipHistory.count) slips")
                    .font(.system(.caption2, design: .monospaced))
                    .foregroundStyle(.secondary)
            }

            if triggerBreakdown.isEmpty {
                Text("Use Craving Rescue or Log Slip when urges hit—your top nicotine triggers will automatically map here.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                let topCount = max(1, triggerBreakdown.first?.count ?? 1)
                ForEach(triggerBreakdown.prefix(4), id: \.trigger) { item in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Label(item.trigger.rawValue, systemImage: item.trigger.systemImage)
                                .font(.caption.weight(.medium))
                            Spacer()
                            Text("\(item.count)")
                                .font(.system(.caption, design: .monospaced).weight(.bold))
                                .foregroundStyle(.secondary)
                        }
                        PixelSegmentedMeter(
                            progress: Double(item.count) / Double(topCount),
                            color: CRTheme.emerald,
                            segments: 14
                        )
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

private struct RewardGoalEditorSheet: View {
    @EnvironmentObject private var store: QuitStore
    @Environment(\.dismiss) private var dismiss

    @State private var title: String = ""
    @State private var costText: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Personal Reward") {
                    TextField("What are you saving for?", text: $title)
                    HStack {
                        Text("$")
                        TextField("Price", text: $costText)
                            .keyboardType(.decimalPad)
                    }
                }
            }
            .navigationTitle("Edit Reward Goal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: { Label("Cancel", systemImage: "xmark") }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        let clean = title.trimmingCharacters(in: .whitespacesAndNewlines)
                        store.profile.rewardTitle = clean.isEmpty ? "Weekend Trip" : clean
                        if let val = Double(costText), val > 0 {
                            store.profile.rewardCost = val
                        }
                        dismiss()
                    } label: {
                        Label("Save", systemImage: "checkmark")
                    }
                }
            }
            .onAppear {
                title = store.profile.rewardTitle
                costText = String(format: "%.0f", store.profile.rewardCost)
            }
        }
    }
}
