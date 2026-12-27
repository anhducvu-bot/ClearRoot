import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var store: QuitStore

    @State private var step: Int = 0
    @State private var nicotineType: NicotineType = .cigarettes
    @State private var usageAmount: Double = 12.0
    @State private var costPerPackage: Double = 10.50
    @State private var quitDate: Date = Date()
    @State private var rewardTitle: String = "Weekend Trip"
    @State private var rewardCost: Double = 250.0

    private let previewMilestones: [(badge: String, title: String, subtitle: String)] = [
        ("DAY 07", "Wild Daisy", "Your first smoke-free week blooms fresh clover and white-gold daisies."),
        ("DAY 21", "Red Tulip", "Taste buds renew as coral tulips and violet lavender bloom alongside."),
        ("DAY 90", "Sunflower", "Dopamine resets under a tall golden sunflower crowning the garden."),
        ("YEAR 2", "Stone Lantern", "Sakura, Ancient Oak, lily pond & glowing lantern complete your sanctuary.")
    ]

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                ForEach(0..<3, id: \.self) { idx in
                    Capsule()
                        .fill(idx <= step ? CRTheme.emerald : Color(.tertiarySystemFill))
                        .frame(height: 5)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 18)

            TabView(selection: $step) {
                stepOneHabit.tag(0)
                stepTwoBaseline.tag(1)
                stepThreeGarden.tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut(duration: 0.25), value: step)

            HStack(spacing: 12) {
                if step > 0 {
                    Button("Back") {
                        step -= 1
                    }
                    .buttonStyle(.bordered)
                }

                Button {
                    if step < 2 {
                        step += 1
                    } else {
                        finishSetup()
                    }
                } label: {
                    Text(step < 2 ? "Continue" : "Start My Garden")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.borderedProminent)
                .tint(CRTheme.emerald)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
        }
        .background(Color(.systemGroupedBackground))
    }

    private var stepOneHabit: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    PixelSpriteIcon(kind: .leaf, color: CRTheme.emerald, size: 36)
                        .padding(.top, 16)

                    Text("ClearRoot")
                        .font(.largeTitle.weight(.bold))

                    Text("Cold-turkey nicotine tracker with a living 7-stage pixel garden growing 1:1 with your clean days and live biological recovery clocks.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("WHAT ARE YOU QUITTING?")
                        .font(.system(.caption, design: .monospaced).weight(.semibold))
                        .foregroundStyle(.secondary)

                    ForEach(NicotineType.allCases) { type in
                        let selected = nicotineType == type
                        Button {
                            nicotineType = type
                            usageAmount = type == .vaping ? 3.5 : type.defaultDailyUnits
                            costPerPackage = type.defaultCostPerPackage
                        } label: {
                            HStack(spacing: 14) {
                                Image(systemName: type.systemImage)
                                    .font(.title3)
                                    .foregroundStyle(selected ? .white : CRTheme.emerald)
                                    .frame(width: 40, height: 40)
                                    .background(selected ? CRTheme.emerald : CRTheme.emerald.opacity(0.14), in: Circle())

                                Text(type.displayName)
                                    .font(.headline)
                                    .foregroundStyle(.primary)

                                Spacer()

                                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(selected ? CRTheme.emerald : .secondary)
                            }
                            .padding(14)
                            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .stroke(selected ? CRTheme.emerald : .clear, lineWidth: 1.5)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
    }

    private var stepTwoBaseline: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Your Baseline")
                        .font(.largeTitle.weight(.bold))
                        .padding(.top, 16)
                    Text("Calculates money saved and expected life back. Stays 100% private on your iPhone.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                VStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(nicotineType.dailyInputPrompt)
                                .font(.subheadline.weight(.semibold))
                            Spacer()
                            Text(nicotineType == .vaping ? String(format: "%.1f", usageAmount) : "\(Int(usageAmount))")
                                .font(.system(.headline, design: .monospaced))
                                .foregroundStyle(CRTheme.emerald)
                        }
                        Slider(
                            value: $usageAmount,
                            in: nicotineType == .vaping ? 0.5...14.0 : 1...40,
                            step: nicotineType == .vaping ? 0.5 : 1
                        )
                        .tint(CRTheme.emerald)
                    }
                    .padding(14)
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("Cost per \(nicotineType.packageName)")
                                .font(.subheadline.weight(.semibold))
                            Spacer()
                            Text(String(format: "$%.2f", costPerPackage))
                                .font(.system(.headline, design: .monospaced))
                                .foregroundStyle(CRTheme.emerald)
                        }
                        Slider(value: $costPerPackage, in: 2...35, step: 0.5)
                            .tint(CRTheme.emerald)
                    }
                    .padding(14)
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                    VStack(alignment: .leading, spacing: 8) {
                        Text("When did you quit?")
                            .font(.subheadline.weight(.semibold))
                        DatePicker("Quit Date", selection: $quitDate, in: ...Date())
                            .labelsHidden()
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Reward Goal (Optional)")
                            .font(.subheadline.weight(.semibold))
                        TextField("e.g., Weekend Trip, Headphones", text: $rewardTitle)
                            .textFieldStyle(.roundedBorder)
                        HStack {
                            Text("Target: $\(Int(rewardCost))")
                                .font(.system(.caption, design: .monospaced))
                                .foregroundStyle(.secondary)
                            Slider(value: $rewardCost, in: 25...1000, step: 25)
                                .tint(CRTheme.amber)
                        }
                    }
                    .padding(14)
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
    }

    private var stepThreeGarden: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Your Living Garden")
                        .font(.largeTitle.weight(.bold))
                        .padding(.top, 16)
                    Text("Every smoke-free stage adds a new pixel plant side by side—growing from an empty plot into a full sanctuary with zero resets.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                VStack(spacing: 0) {
                    GardenPanoramaCanvas(
                        effectiveDays: 730,
                        activeChapterKey: .lantern,
                        isWilted: false,
                        waterBurstTrigger: 0
                    )
                    .frame(height: 184)
                    .frame(maxWidth: .infinity)

                    Divider()

                    HStack(spacing: 8) {
                        Text("Year 2 Sanctuary Preview")
                            .font(.caption.weight(.semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                        Spacer(minLength: 6)
                        Text("7 STAGES · ZERO RESETS")
                            .font(.system(.caption2, design: .monospaced).weight(.bold))
                            .foregroundStyle(CRTheme.emerald)
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                }
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(CRTheme.emerald.opacity(0.35), lineWidth: 1)
                )

                VStack(spacing: 10) {
                    ForEach(previewMilestones, id: \.badge) { item in
                        HStack(alignment: .top, spacing: 12) {
                            Text(item.badge)
                                .font(.system(.caption2, design: .monospaced).weight(.bold))
                                .lineLimit(1)
                                .minimumScaleFactor(0.85)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 5)
                                .background(CRTheme.emerald.opacity(0.14), in: RoundedRectangle(cornerRadius: 7, style: .continuous))
                                .foregroundStyle(CRTheme.emerald)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.title)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.primary)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.85)
                                Text(item.subtitle)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
    }

    private func finishSetup() {
        let dailyNormalized = nicotineType == .vaping ? (usageAmount / 7.0) : usageAmount
        store.completeOnboarding(
            nicotineType: nicotineType,
            dailyUnits: dailyNormalized,
            unitsPerPackage: nicotineType.defaultUnitsPerPackage,
            costPerPackage: costPerPackage,
            quitDate: quitDate,
            rewardTitle: rewardTitle,
            rewardCost: rewardCost
        )
    }
}
