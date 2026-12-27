import SwiftUI

struct ImpactView: View {
    @EnvironmentObject private var store: QuitStore
    @State private var showingRewardEditor = false
    @State private var showingScienceInfo = false

    private var stats: QuitStats { store.stats }

    private var rewardProgress: Double {
        guard store.profile.rewardCost > 0 else { return 0 }
        return min(1.0, stats.moneySaved / store.profile.rewardCost)
    }

    private var triggerBreakdown: [(trigger: CravingTrigger, count: Int)] {
        var counts: [CravingTrigger: Int] = [:]
        for entry in store.profile.cravingsDefeated {
            counts[entry.trigger, default: 0] += 1
        }
        return counts
            .map { (trigger: $0.key, count: $0.value) }
            .sorted { $0.count > $1.count }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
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
            .navigationTitle("Your Impact")
            .sheet(isPresented: $showingRewardEditor) {
                RewardGoalEditorSheet()
                    .environmentObject(store)
            }
            .alert("How Life Reclaimed Is Estimated", isPresented: $showingScienceInfo) {
                Button("Got It", role: .cancel) {}
            } message: {
                Text(store.profile.nicotineType.lifetimeProjectionNote)
            }
        }
    }

    // MARK: - Life Time Reclaimed Hero Card

    private var lifeReclaimedCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("Life Time Reclaimed", systemImage: "heart.circle.fill")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.teal)
                Spacer()
                Button {
                    showingScienceInfo = true
                } label: {
                    Image(systemName: "info.circle")
                        .foregroundStyle(.secondary)
                }
            }

            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("+\(QuitStats.formatReclaimedDuration(minutes: stats.lifeMinutesReclaimed))")
                    .font(.system(size: 36, weight: .bold, design: .rounded).monospacedDigit())
                    .foregroundStyle(.primary)
                Text("estimated")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Text("Every clean day adds back both long-term health longevity and real hours of daily freedom.")
                .font(.footnote)
                .foregroundStyle(.secondary)

            Divider()

            HStack(spacing: 12) {
                miniMetric(
                    title: "Daily Habit Time Freed",
                    value: QuitStats.formatReclaimedDuration(minutes: stats.activeMinutesReclaimed)
                )
                miniMetric(
                    title: "1-Year Est. Gain",
                    value: String(format: "+%.1f days", stats.oneYearLifeDaysProjected)
                )
                miniMetric(
                    title: "10-Year Est. Gain",
                    value: String(format: "+%.2f yrs", stats.tenYearLifeYearsProjected)
                )
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func miniMetric(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(value)
                .font(.subheadline.weight(.bold).monospacedDigit())
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Money Saved & Reward Goal

    private var moneyAndRewardCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("Money Saved", systemImage: "dollarsign.circle.fill")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.green)
                Spacer()
                Button("Edit Goal") {
                    showingRewardEditor = true
                }
                .font(.caption.weight(.semibold))
            }

            HStack(alignment: .firstTextBaseline) {
                Text(formatCurrency(stats.moneySaved))
                    .font(.system(size: 34, weight: .bold, design: .rounded).monospacedDigit())
                Spacer()
                Text("\(formatCurrency(stats.dailySpend))/day")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Reward: \(store.profile.rewardTitle)")
                        .font(.subheadline.weight(.semibold))
                    Spacer()
                    Text("\(Int((rewardProgress * 100).rounded()))%")
                        .font(.caption.weight(.bold).monospacedDigit())
                        .foregroundStyle(.green)
                }

                ProgressView(value: rewardProgress)
                    .tint(.green)

                HStack {
                    Text(rewardProgress >= 1.0 ? "Funded! Treat yourself guilt-free." : "\(formatCurrency(max(0, store.profile.rewardCost - stats.moneySaved))) to go")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("Target \(formatCurrency(store.profile.rewardCost))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(12)
            .background(Color(.tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    // MARK: - Savings Projection Strip

    private var projectionStrip: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Projected Cash Kept")
                .font(.subheadline.weight(.bold))

            HStack(spacing: 10) {
                projectionPill(label: "30 Days", amount: stats.dailySpend * 30)
                projectionPill(label: "90 Days", amount: stats.dailySpend * 90)
                projectionPill(label: "1 Year", amount: stats.dailySpend * 365)
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func projectionPill(label: String, amount: Double) -> some View {
        VStack(spacing: 4) {
            Text(formatCurrency(amount, wholeDollars: true))
                .font(.headline.monospacedDigit())
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color(.tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    // MARK: - Craving Triggers Card

    private var cravingTriggersCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Cravings Defeated", systemImage: "shield.checkered")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.orange)
                Spacer()
                Text("\(store.profile.cravingsDefeated.count) total")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }

            if triggerBreakdown.isEmpty {
                Text("Whenever a craving hits, tap \"Having a Craving?\" on the Today tab. Each wave you survive will map your top triggers here.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } else {
                let topCount = max(1, triggerBreakdown.first?.count ?? 1)
                ForEach(triggerBreakdown.prefix(5), id: \.trigger) { item in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Label(item.trigger.rawValue, systemImage: item.trigger.systemImage)
                                .font(.footnote.weight(.medium))
                            Spacer()
                            Text("\(item.count)")
                                .font(.footnote.weight(.bold).monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                        ProgressView(value: Double(item.count) / Double(topCount))
                            .tint(.orange)
                    }
                }
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func formatCurrency(_ value: Double, wholeDollars: Bool = false) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.maximumFractionDigits = (wholeDollars || value >= 100) ? 0 : 2
        return formatter.string(from: NSNumber(value: value)) ?? String(format: "$%.2f", value)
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
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
                        store.profile.rewardTitle = cleanTitle.isEmpty ? "Personal Reward" : cleanTitle
                        if let val = Double(costText), val > 0 {
                            store.profile.rewardCost = val
                        }
                        dismiss()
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
