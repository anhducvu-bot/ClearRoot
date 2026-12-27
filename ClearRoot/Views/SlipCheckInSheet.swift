import SwiftUI

struct SlipCheckInSheet: View {
    @EnvironmentObject private var store: QuitStore
    @Environment(\.dismiss) private var dismiss

    @State private var selectedTrigger: CravingTrigger = .stress

    private var alreadyWilted: Bool {
        store.isWilted
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("HONEST_CHECK_IN")
                            .font(.system(.caption, design: .monospaced).weight(.semibold))
                            .foregroundStyle(CRTheme.amber)
                        Text("Did you smoke today?")
                            .font(.title2.weight(.bold))
                        Text("No judgment. Being honest keeps your biological clocks accurate and helps you learn what sparked it.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }

                    // 1-tap Trigger Selector
                    VStack(alignment: .leading, spacing: 10) {
                        Text("WHAT SPARKED IT?")
                            .font(.system(.caption2, design: .monospaced).weight(.semibold))
                            .foregroundStyle(.secondary)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(CravingTrigger.allCases) { trigger in
                                    let on = selectedTrigger == trigger
                                    Button {
                                        selectedTrigger = trigger
                                    } label: {
                                        Label(trigger.rawValue, systemImage: trigger.systemImage)
                                            .font(.caption.weight(.semibold))
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 8)
                                            .background(
                                                on ? Color.primary : Color(.secondarySystemGroupedBackground),
                                                in: Capsule()
                                            )
                                            .foregroundStyle(on ? Color(.systemBackground) : .primary)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }

                    // Option A: Quick Slip (Wilt 24h & Revive)
                    Button {
                        guard !alreadyWilted else { return }
                        store.logQuickSlip(trigger: selectedTrigger)
                        dismiss()
                    } label: {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("Quick Slip (1 cig / few puffs)")
                                    .font(.headline)
                                    .foregroundStyle(.primary)
                                Spacer()
                                Text("WILT 24H")
                                    .font(.system(.caption2, design: .monospaced).weight(.bold))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(CRTheme.amber.opacity(0.18), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                                    .foregroundStyle(CRTheme.amber)
                            }

                            Text(
                                alreadyWilted
                                ? "Already wilted from a recent slip — back-to-back nicotine re-sensitizes brain receptors, so a clean Fresh Start gives you a true biological baseline."
                                : "Science: Treating one slip as total failure triggers the \"What-the-Hell Effect\" into full relapse. Your 72h nicotine detox resets honestly, while your newest plant wilts 24h instead of erasing your garden."
                            )
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .stroke(alreadyWilted ? Color.clear : CRTheme.amber.opacity(0.75), lineWidth: 1.5)
                        )
                    }
                    .buttonStyle(.plain)
                    .disabled(alreadyWilted)
                    .opacity(alreadyWilted ? 0.55 : 1.0)

                    // Option B: Full Relapse (Fresh Start Day 0)
                    Button {
                        store.recordFullRelapseReset()
                        dismiss()
                    } label: {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("Full Relapse · Start Fresh")
                                    .font(.headline)
                                    .foregroundStyle(.primary)
                                Spacer()
                                Text("DAY 00")
                                    .font(.system(.caption2, design: .monospaced).weight(.bold))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(CRTheme.rose.opacity(0.18), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                                    .foregroundStyle(CRTheme.rose)
                            }

                            Text("Science: Extinction learning takes practice—most lifelong quitters succeed across multiple attempts. Your best streak stays saved while a new garden starts clean today.")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
                .padding(16)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Log a Slip")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Label("Cancel", systemImage: "xmark")
                    }
                }
            }
        }
    }
}
