import SwiftUI

struct BodyRenewalView: View {
    @EnvironmentObject private var store: QuitStore
    @State private var selectedSegment = 0

    private var elapsedHours: Double {
        store.stats.elapsedSeconds / 3_600.0
    }

    private var currentDay: Int {
        store.stats.wholeDays
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    Picker("View", selection: $selectedSegment) {
                        Text("Renewal Clocks").tag(0)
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

    // MARK: - Biological Renewal Clocks

    private var clocksSection: some View {
        VStack(spacing: 12) {
            let completedCount = BodyRenewalData.renewalClocks.filter { $0.isComplete(elapsedHours: elapsedHours) }.count
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("\(completedCount) of \(BodyRenewalData.renewalClocks.count) Biological Clocks Complete")
                        .font(.subheadline.weight(.bold))
                    Text("Real human cellular recovery milestones running 1:1 with your clean time.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            .padding(16)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .padding(.horizontal, 16)

            ForEach(BodyRenewalData.renewalClocks) { clock in
                let prog = clock.progress(elapsedHours: elapsedHours)
                let done = clock.isComplete(elapsedHours: elapsedHours)

                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 12) {
                        Image(systemName: clock.systemImage)
                            .font(.title3)
                            .foregroundStyle(done ? .white : Color("AccentColor"))
                            .frame(width: 40, height: 40)
                            .background(
                                done ? Color("AccentColor") : Color("AccentColor").opacity(0.14),
                                in: Circle()
                            )

                        VStack(alignment: .leading, spacing: 2) {
                            HStack {
                                Text(clock.title)
                                    .font(.headline)
                                Spacer()
                                if done {
                                    Label("Done", systemImage: "checkmark.circle.fill")
                                        .font(.caption.weight(.bold))
                                        .foregroundStyle(Color("AccentColor"))
                                } else {
                                    Text("\(Int((prog * 100).rounded()))%")
                                        .font(.caption.weight(.bold).monospacedDigit())
                                        .foregroundStyle(.secondary)
                                }
                            }
                            Text("Target: \(clock.targetLabel)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }

                    ProgressView(value: prog)
                        .tint(done ? Color("AccentColor") : .teal)

                    Text(done ? clock.completedMessage : clock.shortDescription)
                        .font(.footnote)
                        .foregroundStyle(done ? .primary : .secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(16)
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .padding(.horizontal, 16)
            }
        }
    }

    // MARK: - Daily Discovery Archive

    private var dailyArchiveSection: some View {
        VStack(spacing: 12) {
            ForEach(BodyRenewalData.dailyCards) { card in
                let unlocked = card.day <= currentDay
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Day \(card.day)")
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 9)
                            .padding(.vertical, 4)
                            .background(
                                unlocked ? Color("AccentColor").opacity(0.16) : Color(.tertiarySystemFill),
                                in: Capsule()
                            )
                            .foregroundStyle(unlocked ? Color("AccentColor") : .secondary)

                        if card.day == currentDay {
                            Text("TODAY")
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(.orange)
                        }

                        Spacer()

                        if !unlocked {
                            let daysLeft = card.day - currentDay
                            Label("In \(daysLeft)d", systemImage: "lock.fill")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                        }
                    }

                    Text(card.headline)
                        .font(.headline)
                        .foregroundStyle(unlocked ? .primary : .secondary)

                    if unlocked {
                        Text(card.bodyChange)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)

                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "sparkles")
                                .font(.caption)
                                .foregroundStyle(.orange)
                                .padding(.top, 2)
                            Text(card.funFact)
                                .font(.footnote)
                                .foregroundStyle(.primary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.orange.opacity(0.09), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    } else {
                        Text("Stay nicotine-free to unlock Day \(card.day)'s body update and fun fact.")
                            .font(.footnote)
                            .foregroundStyle(.tertiary)
                    }
                }
                .padding(16)
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .padding(.horizontal, 16)
            }
        }
    }
}
