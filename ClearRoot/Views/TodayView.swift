import SwiftUI

struct TodayView: View {
    @EnvironmentObject private var store: QuitStore
    @State private var showingCravingRescue = false
    @State private var showingHarvestSheet = false

    private var stats: QuitStats { store.stats }
    private var plant: PlantSpecies { store.activePlant }
    private var stage: PlantStage { store.currentPlantStage }
    private var todayCard: DailyBodyCard { store.todayBodyCard }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    if store.profile.previewDayOffset > 0 {
                        previewBanner
                    }

                    plantHeroCard
                    liveStreakCard
                    cravingRescueButton
                    dailyBodyCard
                    quickStatsGrid
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("ClearRoot")
            .sheet(isPresented: $showingCravingRescue) {
                CravingRescueView()
                    .environmentObject(store)
            }
            .sheet(isPresented: $showingHarvestSheet) {
                HarvestPlantSheet()
                    .environmentObject(store)
            }
        }
    }

    // MARK: - Preview Indicator

    private var previewBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: "eye.fill")
                .foregroundStyle(.orange)
            Text("Preview Mode: +\(Int(store.profile.previewDayOffset)) days ahead")
                .font(.footnote.weight(.semibold))
            Spacer()
            Button("Reset") {
                store.profile.previewDayOffset = 0
            }
            .font(.footnote.weight(.semibold))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Color.orange.opacity(0.14), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    // MARK: - Hero Plant Card

    private var plantHeroCard: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .topLeading) {
                PlantCanvasView(
                    speciesID: plant.id,
                    plantDays: store.activePlantDays,
                    airClarity: store.airClarity
                )
                .frame(height: 250)

                HStack {
                    Label("Day \(Int(store.activePlantDays)) of \(Int(plant.cycleDays))", systemImage: "leaf.fill")
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(.ultraThinMaterial, in: Capsule())

                    Spacer()

                    Text(stage.name)
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(.ultraThinMaterial, in: Capsule())
                }
                .padding(12)
            }
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(plant.commonName)
                            .font(.title3.weight(.bold))
                        Text(plant.scientificName)
                            .font(.caption.italic())
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text("\(Int((store.currentPlantProgress * 100).rounded()))%")
                        .font(.subheadline.weight(.bold).monospacedDigit())
                        .foregroundStyle(Color("AccentColor"))
                }

                ProgressView(value: store.currentPlantProgress)
                    .tint(Color("AccentColor"))

                Text(stage.summary)
                    .font(.subheadline)
                    .foregroundStyle(.primary)

                Text(stage.botanicalNote)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if store.isPlantHarvestReady {
                    Button {
                        showingHarvestSheet = true
                    } label: {
                        Label("Harvest \(plant.commonName) & Plant Next", systemImage: "sparkles")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                    }
                    .buttonStyle(.borderedProminent)
                    .padding(.top, 4)
                }
            }
            .padding(16)
        }
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: .black.opacity(0.05), radius: 8, y: 3)
    }

    // MARK: - Live Quit Counter

    private var liveStreakCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("NICOTINE-FREE TIME")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
                Spacer()
                Text("Cold Turkey")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Color("AccentColor"))
            }

            HStack(spacing: 10) {
                timeUnitBox(value: stats.wholeDays, label: "DAYS")
                timeUnitBox(value: stats.hoursRemainder, label: "HRS")
                timeUnitBox(value: stats.minutesRemainder, label: "MIN")
                timeUnitBox(value: stats.secondsRemainder, label: "SEC")
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func timeUnitBox(value: Int, label: String) -> some View {
        VStack(spacing: 3) {
            Text(String(format: "%02d", value))
                .font(.title2.weight(.bold).monospacedDigit())
            Text(label)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color(.tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    // MARK: - Craving Rescue CTA

    private var cravingRescueButton: some View {
        Button {
            showingCravingRescue = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "wind")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(Color.white.opacity(0.20), in: Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Text("Having a Craving?")
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text("Ride out the 3-minute wave with guided breathing")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.88))
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.85))
            }
            .padding(14)
            .background(
                LinearGradient(
                    colors: [
                        Color(red: 0.16, green: 0.50, blue: 0.34),
                        Color(red: 0.12, green: 0.39, blue: 0.32)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: RoundedRectangle(cornerRadius: 18, style: .continuous)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Daily "What's Changing in You" + Fun Fact Card

    private var dailyBodyCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("What's Changing Today", systemImage: "heart.text.square.fill")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Color("AccentColor"))
                Spacer()
                Text("Day \(todayCard.day)")
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(Color("AccentColor").opacity(0.14), in: Capsule())
                    .foregroundStyle(Color("AccentColor"))
            }

            Text(todayCard.headline)
                .font(.headline)

            Text(todayCard.bodyChange)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "sparkles")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.orange)
                    .padding(.top, 2)

                VStack(alignment: .leading, spacing: 3) {
                    Text("Daily Fun Fact")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.orange)
                    Text(todayCard.funFact)
                        .font(.footnote)
                        .foregroundStyle(.primary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.orange.opacity(0.10), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    // MARK: - Quick 2x2 Impact Grid

    private var quickStatsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
            statTile(
                title: "Money Saved",
                value: formatCurrency(stats.moneySaved),
                subtitle: "\(formatCurrency(stats.dailySpend))/day back",
                icon: "dollarsign.circle.fill",
                tint: .green
            )

            statTile(
                title: "Life Reclaimed",
                value: "+\(QuitStats.formatReclaimedDuration(minutes: stats.lifeMinutesReclaimed))",
                subtitle: "est. health time",
                icon: "clock.arrow.circlepath",
                tint: .teal
            )

            statTile(
                title: "\(store.profile.nicotineType.unitPlural.capitalized) Skipped",
                value: formatUnits(stats.unitsAvoided),
                subtitle: store.profile.nicotineType.displayName,
                icon: store.profile.nicotineType.systemImage,
                tint: .indigo
            )

            statTile(
                title: "Cravings Beaten",
                value: "\(store.profile.cravingsDefeated.count)",
                subtitle: "waves survived",
                icon: "shield.checkered",
                tint: .orange
            )
        }
    }

    private func statTile(title: String, value: String, subtitle: String, icon: String, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(tint)

            Text(value)
                .font(.title3.weight(.bold).monospacedDigit())
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.caption.weight(.semibold))
                Text(subtitle)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.maximumFractionDigits = value >= 100 ? 0 : 2
        return formatter.string(from: NSNumber(value: value)) ?? String(format: "$%.2f", value)
    }

    private func formatUnits(_ value: Double) -> String {
        if value < 10 && store.profile.nicotineType == .vaping {
            return String(format: "%.1f", value)
        }
        return "\(Int(value.rounded(.down)))"
    }
}

// MARK: - Harvest Sheet

private struct HarvestPlantSheet: View {
    @EnvironmentObject private var store: QuitStore
    @Environment(\.dismiss) private var dismiss
    @State private var nextPlant: PlantSpeciesID = .cherryTomato

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "trophy.fill")
                    .font(.system(size: 52))
                    .foregroundStyle(.yellow)
                    .padding(.top, 12)

                Text("Harvest Ready!")
                    .font(.title.weight(.bold))

                Text("Your \(store.activePlant.commonName) reached full maturity after \(Int(store.activePlant.cycleDays)) real days! Save it to your Greenhouse and plant your next crop—your nicotine-free streak stays untouched.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                VStack(alignment: .leading, spacing: 10) {
                    Text("Choose your next plant")
                        .font(.headline)

                    ForEach(PlantCatalog.all) { species in
                        Button {
                            nextPlant = species.id
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(species.commonName)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(.primary)
                                    Text("\(species.idealGoalLabel) — \(species.tagline)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: nextPlant == species.id ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(nextPlant == species.id ? Color("AccentColor") : .secondary)
                            }
                            .padding(12)
                            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal)

                Spacer()

                Button {
                    store.harvestCurrentPlant(nextSpeciesID: nextPlant)
                    dismiss()
                } label: {
                    Text("Harvest & Plant \(PlantCatalog.species(for: nextPlant).commonName)")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.borderedProminent)
                .padding(.horizontal)
                .padding(.bottom, 12)
            }
            .onAppear {
                switch store.profile.activePlantID {
                case .basil: nextPlant = .cherryTomato
                case .cherryTomato: nextPlant = .sunflower
                case .sunflower: nextPlant = .sunflower
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Later") { dismiss() }
                }
            }
        }
    }
}
