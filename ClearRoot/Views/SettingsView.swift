import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: QuitStore
    @State private var showingSlipSheet = false
    @State private var costText: String = ""
    @State private var dailyText: String = ""

    var body: some View {
        NavigationStack {
            Form {
                specimenSection
                greenhouseShelfSection
                habitProfileSection
                previewSection
                slipAndResetSection
            }
            .navigationTitle("Garden")
            .onAppear {
                syncTextFields()
            }
            .sheet(isPresented: $showingSlipSheet) {
                SlipCheckInSheet()
                    .environmentObject(store)
            }
        }
    }

    // MARK: - Specimen Picker

    private var specimenSection: some View {
        Section {
            ForEach(PlantCatalog.all) { species in
                let active = store.profile.activePlantID == species.id
                let prog = species.progress(forPlantDay: store.activePlantDays)

                Button {
                    store.switchPlant(to: species.id, resetPlantClock: false)
                } label: {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(species.codeName)
                                    .font(.system(.caption2, design: .monospaced))
                                    .foregroundStyle(.secondary)
                                Text(species.commonName)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.primary)
                            }
                            Spacer()
                            Text(active ? "ACTIVE" : "\(Int(species.cycleDays))D")
                                .font(.system(.caption2, design: .monospaced).weight(.bold))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(
                                    active ? CRTheme.emerald : Color(.tertiarySystemGroupedBackground),
                                    in: RoundedRectangle(cornerRadius: 6, style: .continuous)
                                )
                                .foregroundStyle(active ? .white : .secondary)
                        }
                        PixelSegmentedMeter(progress: prog, color: active ? CRTheme.emerald : .secondary, segments: 14)
                    }
                    .padding(.vertical, 4)
                }
                .buttonStyle(.plain)
            }
        } header: {
            Text("Pixel Specimen")
        } footer: {
            Text("Switching specimens preserves your clean days and maps them 1:1 onto that plant's real botanical cycle.")
        }
    }

    // MARK: - Harvested Greenhouse Shelf

    private var greenhouseShelfSection: some View {
        Section {
            if store.profile.harvestedPlants.isEmpty {
                HStack(spacing: 12) {
                    Image(systemName: "leaf.circle")
                        .font(.title2)
                        .foregroundStyle(CRTheme.emerald)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Harvest Shelf")
                            .font(.subheadline.weight(.semibold))
                        Text("Complete your \(Int(store.activePlant.cycleDays))-day \(store.activePlant.commonName) to collect it here.")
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
                            .foregroundStyle(CRTheme.amber)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(species.commonName)
                                .font(.subheadline.weight(.semibold))
                            Text("Harvested on Day \(item.quitDayAtHarvest)")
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
            Text("Harvested (\(store.profile.harvestedPlants.count))")
        }
    }

    // MARK: - Habit Profile

    private var habitProfileSection: some View {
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

    // MARK: - Growth Preview

    private var previewSection: some View {
        Section {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Time-Travel Preview")
                    Spacer()
                    Text("+\(Int(store.profile.previewDayOffset))D")
                        .font(.system(.subheadline, design: .monospaced).weight(.semibold))
                        .foregroundStyle(store.profile.previewDayOffset > 0 ? CRTheme.amber : .secondary)
                }

                Slider(value: $store.profile.previewDayOffset, in: 0...120, step: 1)
                    .tint(CRTheme.amber)
            }

            if store.profile.previewDayOffset > 0 {
                Button("Return to Real Time") {
                    store.profile.previewDayOffset = 0
                }
            }
        } header: {
            Text("Growth Preview")
        } footer: {
            Text("Scrub forward to preview pixel plant stages and body clocks across 30, 60, 90, and 120 days.")
        }
    }

    // MARK: - Honest Slip & Past Attempts

    private var slipAndResetSection: some View {
        Section {
            if store.profile.bestStreakSeconds > 0 {
                HStack {
                    Text("Best Previous Streak")
                    Spacer()
                    Text(QuitStats.formatCompactDuration(minutes: store.profile.bestStreakSeconds / 60.0))
                        .font(.system(.subheadline, design: .monospaced))
                        .foregroundStyle(.secondary)
                }
            }

            Button {
                showingSlipSheet = true
            } label: {
                Label("Log a Slip or Start Fresh", systemImage: "exclamationmark.bubble")
                    .foregroundStyle(CRTheme.amber)
            }
        } footer: {
            Text("Attempt #\(store.profile.totalAttempts) · Quick Slip wilts your plant 24h instead of erasing your progress.")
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
