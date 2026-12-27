import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var store: QuitStore

    @State private var step: Int = 0
    @State private var nicotineType: NicotineType = .cigarettes
    @State private var usageAmount: Double = 12.0 // cigarettes/day, pouches/day, or pods/week
    @State private var costPerPackage: Double = 10.50
    @State private var quitDate: Date = Date()
    @State private var selectedPlant: PlantSpeciesID = .sunflower
    @State private var rewardTitle: String = "New Headphones"
    @State private var rewardCost: Double = 200.0

    var body: some View {
        VStack(spacing: 0) {
            // Top step indicator
            HStack(spacing: 8) {
                ForEach(0..<3, id: \.self) { idx in
                    Capsule()
                        .fill(idx <= step ? Color("AccentColor") : Color(.tertiarySystemFill))
                        .frame(height: 5)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 18)

            TabView(selection: $step) {
                stepOneHabit.tag(0)
                stepTwoBaseline.tag(1)
                stepThreePlant.tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut(duration: 0.25), value: step)

            // Bottom action bar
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
                    Text(step < 2 ? "Continue" : "Plant Seed & Start")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.borderedProminent)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
        }
        .background(Color(.systemGroupedBackground))
    }

    // MARK: - Step 1: Habit Type

    private var stepOneHabit: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 40))
                        .foregroundStyle(Color("AccentColor"))
                        .padding(.top, 16)

                    Text("Welcome to ClearRoot")
                        .font(.largeTitle.weight(.bold))

                    Text("Quit cold turkey with a real plant growing 1:1 with your clean days—and real daily updates on how your body is healing.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("What are you quitting?")
                        .font(.headline)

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
                                    .foregroundStyle(selected ? .white : Color("AccentColor"))
                                    .frame(width: 42, height: 42)
                                    .background(
                                        selected ? Color("AccentColor") : Color("AccentColor").opacity(0.14),
                                        in: Circle()
                                    )

                                Text(type.displayName)
                                    .font(.headline)
                                    .foregroundStyle(.primary)

                                Spacer()

                                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(selected ? Color("AccentColor") : .secondary)
                            }
                            .padding(14)
                            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .stroke(selected ? Color("AccentColor") : .clear, lineWidth: 2)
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

    // MARK: - Step 2: Baseline & Quit Date

    private var stepTwoBaseline: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Your Baseline")
                        .font(.largeTitle.weight(.bold))
                        .padding(.top, 16)
                    Text("Used to calculate money saved and estimated life time reclaimed—everything stays 100% private on your iPhone.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                VStack(spacing: 14) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(nicotineType.dailyInputPrompt)
                                .font(.subheadline.weight(.semibold))
                            Spacer()
                            Text(nicotineType == .vaping ? String(format: "%.1f", usageAmount) : "\(Int(usageAmount))")
                                .font(.headline.monospacedDigit())
                                .foregroundStyle(Color("AccentColor"))
                        }
                        Slider(
                            value: $usageAmount,
                            in: nicotineType == .vaping ? 0.5...14.0 : 1...40,
                            step: nicotineType == .vaping ? 0.5 : 1
                        )
                        .tint(Color("AccentColor"))
                    }
                    .padding(14)
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("Cost per \(nicotineType.packageName)")
                                .font(.subheadline.weight(.semibold))
                            Spacer()
                            Text(String(format: "$%.2f", costPerPackage))
                                .font(.headline.monospacedDigit())
                                .foregroundStyle(Color("AccentColor"))
                        }
                        Slider(value: $costPerPackage, in: 2...35, step: 0.5)
                            .tint(Color("AccentColor"))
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
                        Text("First Reward to Save For (Optional)")
                            .font(.subheadline.weight(.semibold))
                        TextField("e.g., Running Shoes, Trip", text: $rewardTitle)
                            .textFieldStyle(.roundedBorder)
                        HStack {
                            Text("Target: $\(Int(rewardCost))")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                            Slider(value: $rewardCost, in: 25...1000, step: 25)
                                .tint(.green)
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

    // MARK: - Step 3: Real Plant Choice

    private var stepThreePlant: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Pick Your Plant")
                        .font(.largeTitle.weight(.bold))
                        .padding(.top, 16)
                    Text("Each plant grows on its real botanical schedule—day for day. When you harvest one, you can plant the next!")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                // Live miniature mature preview of selected plant
                PlantCanvasView(
                    speciesID: selectedPlant,
                    plantDays: PlantCatalog.species(for: selectedPlant).cycleDays,
                    airClarity: 1.0
                )
                .frame(height: 170)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                VStack(spacing: 10) {
                    ForEach(PlantCatalog.all) { species in
                        let selected = selectedPlant == species.id
                        Button {
                            selectedPlant = species.id
                        } label: {
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 3) {
                                    HStack(spacing: 6) {
                                        Text(species.commonName)
                                            .font(.headline)
                                            .foregroundStyle(.primary)
                                        Text(species.idealGoalLabel)
                                            .font(.caption2.weight(.bold))
                                            .padding(.horizontal, 7)
                                            .padding(.vertical, 3)
                                            .background(Color("AccentColor").opacity(0.14), in: Capsule())
                                            .foregroundStyle(Color("AccentColor"))
                                    }
                                    Text(species.tagline)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(selected ? Color("AccentColor") : .secondary)
                            }
                            .padding(14)
                            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .stroke(selected ? Color("AccentColor") : .clear, lineWidth: 2)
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

    private func finishSetup() {
        let dailyNormalized = nicotineType == .vaping ? (usageAmount / 7.0) : usageAmount
        store.completeOnboarding(
            nicotineType: nicotineType,
            dailyUnits: dailyNormalized,
            unitsPerPackage: nicotineType.defaultUnitsPerPackage,
            costPerPackage: costPerPackage,
            quitDate: quitDate,
            plantID: selectedPlant,
            rewardTitle: rewardTitle,
            rewardCost: rewardCost
        )
    }
}
