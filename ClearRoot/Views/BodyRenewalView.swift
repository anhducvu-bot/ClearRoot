import SwiftUI

struct BodyRenewalView: View {
    @EnvironmentObject private var store: QuitStore
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var selectedSegment = 0

    private var elapsedHours: Double { store.stats.elapsedSeconds / 3_600.0 }
    private var currentDay: Int { store.stats.wholeDays }
    private var isRegular: Bool { horizontalSizeClass == .regular }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    Picker("View", selection: $selectedSegment) {
                        Text("Bio Clocks").tag(0)
                        Text("Daily Facts").tag(1)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 16)

                    if selectedSegment == 0 {
                        clocksSection
                    } else {
                        dailyArchiveSection
                    }
                }
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Body Renewal")
        }
    }

    private var completedClockCount: Int {
        BodyRenewalData.renewalClocks.filter { clock in
            let hours = clock.id == "nicotine_zero" ? store.stats.detoxHoursElapsed : elapsedHours
            return clock.isComplete(elapsedHours: hours) && !(clock.id == "nicotine_zero" && store.isWilted)
        }.count
    }

    private var clocksSection: some View {
        let cols = isRegular
            ? [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
            : [GridItem(.flexible())]

        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("RENEWAL_CLOCKS")
                    .font(.system(.caption, design: .monospaced).weight(.bold))
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(completedClockCount) / \(BodyRenewalData.renewalClocks.count) COMPLETE")
                    .font(.system(.caption2, design: .monospaced).weight(.bold))
                    .foregroundStyle(CRTheme.emerald)
            }
            .padding(.horizontal, 18)

            LazyVGrid(columns: cols, spacing: 12) {
                ForEach(BodyRenewalData.renewalClocks) { clock in
                    let hours = clock.id == "nicotine_zero" ? store.stats.detoxHoursElapsed : elapsedHours
                    let prog = clock.progress(elapsedHours: hours)
                    let done = clock.isComplete(elapsedHours: hours) && !(clock.id == "nicotine_zero" && store.isWilted)

                    VStack(alignment: .leading, spacing: 10) {
                        HStack(alignment: .top, spacing: 10) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 9, style: .continuous)
                                    .fill(done ? CRTheme.emerald.opacity(0.16) : Color(.tertiarySystemGroupedBackground))
                                    .frame(width: 32, height: 32)
                                Image(systemName: clock.systemImage)
                                    .font(.subheadline)
                                    .foregroundStyle(done ? CRTheme.emerald : .secondary)
                            }

                            VStack(alignment: .leading, spacing: 2) {
                                Text(clock.title)
                                    .font(.subheadline.weight(.semibold))
                                    .fixedSize(horizontal: false, vertical: true)
                                Text("TARGET · \(clock.targetLabel.uppercased())")
                                    .font(.system(.caption2, design: .monospaced))
                                    .foregroundStyle(.secondary)
                            }

                            Spacer(minLength: 4)

                            Text(done ? "DONE" : "\(Int((prog * 100).rounded()))%")
                                .font(.system(.caption, design: .monospaced).weight(.bold))
                                .foregroundStyle(done ? CRTheme.emerald : .secondary)
                        }

                        PixelSegmentedMeter(
                            progress: done ? 1.0 : prog,
                            color: done ? CRTheme.emerald : CRTheme.sky,
                            segments: 16
                        )

                        Text(done ? clock.completedMessage : clock.shortDescription)
                            .font(.caption)
                            .foregroundStyle(done ? .primary : .secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private var dailyArchiveSection: some View {
        let cols = isRegular
            ? [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
            : [GridItem(.flexible())]

        return LazyVGrid(columns: cols, spacing: 12) {
            ForEach(BodyRenewalData.dailyCards) { card in
                let unlocked = card.day <= currentDay
                VStack(alignment: .leading, spacing: 9) {
                    HStack {
                        Text("DAY \(String(format: "%02d", card.day))")
                            .font(.system(.caption2, design: .monospaced).weight(.bold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                unlocked ? CRTheme.emerald.opacity(0.16) : Color(.tertiarySystemGroupedBackground),
                                in: RoundedRectangle(cornerRadius: 6, style: .continuous)
                            )
                            .foregroundStyle(unlocked ? CRTheme.emerald : .secondary)

                        if card.day == currentDay {
                            Text("TODAY")
                                .font(.system(.caption2, design: .monospaced).weight(.bold))
                                .foregroundStyle(CRTheme.amber)
                        }

                        Spacer()

                        if !unlocked {
                            Label("IN \(card.day - currentDay)D", systemImage: "lock.fill")
                                .font(.system(.caption2, design: .monospaced).weight(.semibold))
                                .foregroundStyle(.secondary)
                        }
                    }

                    Text(card.headline)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(unlocked ? .primary : .secondary)
                        .fixedSize(horizontal: false, vertical: true)

                    if unlocked {
                        Text(card.bodyChange)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)

                        HStack(alignment: .top, spacing: 4) {
                            Text("FACT //")
                                .font(.system(.caption2, design: .monospaced).weight(.bold))
                                .foregroundStyle(CRTheme.amber)
                            Text(card.funFact)
                                .font(.caption)
                                .foregroundStyle(.primary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    } else {
                        Text("Stay nicotine-free to unlock Day \(card.day)'s body log and science fact.")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
        }
        .padding(.horizontal, 16)
    }
}
