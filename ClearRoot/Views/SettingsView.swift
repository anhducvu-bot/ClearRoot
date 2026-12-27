import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: QuitStore
    @State private var showingResetAlert = false
    @State private var costText: String = ""
    @State private var dailyText: String = ""

    var body: some View {
        NavigationStack {
            Form {
                greenhouseSection
                plantPickerSection
                habitSection
                previewSection
                freshStartSection
            }
            .navigationTitle("Greenhouse")
            .onAppear {
                syncTextFields()
            }
            .alert("Start Fresh Today?", isPresented: $showingResetAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Reset Quit Clock", role: .destructive) {
                    store.recordFreshStart()
                }
            } message: {
                Text("Slips happen—quitting is a skill. Your best streak and defeated cravings stay saved while your clock and current plant start fresh right now.")
            }
        }
    }

    // MARK: - Harvested Greenhouse Shelf

    private var greenhouseSection: some View {
        Section {
            if store.profile.harvestedPlants.isEmpty {
                HStack(spacing: 12) {
                    Image(systemName: "leaf.circle")
                        .font(.title2)
                        .foregroundStyle(Color("AccentColor"))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Your Greenhouse Shelf")
                            .font(.subheadline.weight(.semibold))
                        Text("Complete your current \(Int(store.activePlant.cycleDays))-day \(store.activePlant.commonName) to harvest and display it here.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 4)
            } else {
                ForEach(store.profile.harvestedPlants) { item in
                    let species = PlantCatalog.species(for: item.speciesID)
                    HStack {
                        Image(systemName: "trophy.fill")
                            .foregroundStyle(.yellow)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(species.commonName)
                                .font(.subheadline.weight(.semibold))
                            Text("Harvested on Quit Day \(item.quitDayAtHarvest)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text(item.harvestedDate, style: .date)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        } header: {
            Text("Harvested Plants (\(store.profile.harvestedPlants.count))")
        }
    }

    // MARK: - Active Plant Picker

    private var plantPickerSection: some View {
        Section {
            ForEach(PlantCatalog.all) { species in
                Button {
                    store.switchPlant(to: species.id, resetPlantClock: false)
                } label: {
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(species.commonName)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.primary)
                            Text("\(species.idealGoalLabel) • \(species.tagline)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        if store.profile.activePlantID == species.id {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(Color("AccentColor"))
                        }
                    }
                }
            }
        } header: {
            Text("Active Plant Cycle")
        } footer: {
            Text("Switching plants keeps your real quit days intact and matches your current progress to that plant's real botanical cycle.")
        }
    }

    // MARK: - Habit Profile

    private var habitSection: some View {
        Section("Quit Profile") {
            DatePicker(
                "Quit Date & Time",
                selection: $store.profile.quitDate,
                in: ...Date()
            )
            .onChange(of: store.profile.quitDate) { _, newValue in
                if store.profile.harvestedPlants.isEmpty {
                    store.profile.plantStartDate = newValue
                }
            }

            Picker("Nicotine Type", selection: $store.profile.nicotineType) {
                ForEach(NicotineType.allCases) { type in
                    Text(type.displayName).tag(type)
                }
            }
            .onChange(of: store.profile.nicotineType) { _, newType in
                store.profile.unitsPerPackage = newType.defaultUnitsPerPackage
            }

            HStack {
                Text(store.profile.nicotineType == .vaping ? "Pods / week" : "\(store.profile.nicotineType.unitPlural.capitalized) / day")
                Spacer()
                TextField("12", text: $dailyText)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 80)
                    .onChange(of: dailyText) { _, val in
                        if let num = Double(val), num >= 0 {
                            store.profile.dailyUnits = store.profile.nicotineType == .vaping ? (num / 7.0) : num
                        }
                    }
            }

            HStack {
                Text("Cost per \(store.profile.nicotineType.packageName)")
                Spacer()
                Text("$")
                    .foregroundStyle(.secondary)
                TextField("10.50", text: $costText)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 80)
                    .onChange(of: costText) { _, val in
                        if let num = Double(val), num >= 0 {
                            store.profile.costPerPackage = num
                        }
                    }
            }
        }
    }

    // MARK: - Time-Travel Preview

    private var previewSection: some View {
        Section {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Preview Future Day")
                    Spacer()
                    Text("+\(Int(store.profile.previewDayOffset)) days")
                        .font(.subheadline.weight(.semibold).monospacedDigit())
                        .foregroundStyle(store.profile.previewDayOffset > 0 ? .orange : .secondary)
                }

                Slider(value: $store.profile.previewDayOffset, in: 0...120, step: 1)
                    .tint(.orange)
            }

            if store.profile.previewDayOffset > 0 {
                Button("Return to Real Time") {
                    store.profile.previewDayOffset = 0
                }
            }
        } header: {
            Text("Growth Preview")
        } footer: {
            Text("Scrub forward to preview how your plant blooms and how body renewal clocks progress over 30, 60, 90, and 120 days.")
        }
    }

    // MARK: - Fresh Start

    private var freshStartSection: some View {
        Section {
            if store.profile.bestStreakSeconds > 0 {
                HStack {
                    Text("Best Previous Streak")
                    Spacer()
                    Text(QuitStats.formatReclaimedDuration(minutes: store.profile.bestStreakSeconds / 60.0))
                        .foregroundStyle(.secondary)
                }
            }

            Button(role: .destructive) {
                showingResetAlert = true
            } label: {
                Label("Slip-Up? Start Fresh Today", systemImage: "arrow.counterclockwise")
            }
        } footer: {
            Text("Attempt #\(store.profile.totalAttempts) • Every smoke-free hour still strengthened your body.")
        }
    }

    private func syncTextFields() {
        let displayDaily = store.profile.nicotineType == .vaping
            ? store.profile.dailyUnits * 7.0
            : store.profile.dailyUnits
        dailyText = String(format: "%.1f", displayDaily)
        costText = String(format: "%.2f", store.profile.costPerPackage)
    }
}
