import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: QuitStore
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    @State private var showingSlipSheet = false
    @State private var costText: String = ""
    @State private var dailyText: String = ""
    @State private var waterBurstCount = 0
    @FocusState private var focusedField: InputField?

    private enum InputField {
        case daily
        case cost
    }

    private var isRegular: Bool { horizontalSizeClass == .regular }
    private var chapter: GardenChapter { store.currentChapter }

    private let previewJumps: [(label: String, days: Double)] = [
        ("D0", 0),
        ("D7", 7),
        ("D21", 21),
        ("D90", 90),
        ("D180", 180),
        ("1Y", 365),
        ("2Y", 730)
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    heroSanctuaryCard
                    roadmapSection

                    if isRegular {
                        HStack(alignment: .top, spacing: 14) {
                            quitProfileCard
                                .frame(maxWidth: .infinity)
                            VStack(spacing: 14) {
                                timeTravelCard
                                slipAndResetCard
                            }
                            .frame(maxWidth: .infinity)
                        }
                    } else {
                        timeTravelCard
                        quitProfileCard
                        slipAndResetCard
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Garden")
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        focusedField = nil
                    }
                }
            }
            .onAppear {
                syncTextFields()
            }
            .sheet(isPresented: $showingSlipSheet) {
                SlipCheckInSheet()
                    .environmentObject(store)
            }
        }
    }

    // MARK: - Hero Living Sanctuary Panorama

    private var heroSanctuaryCard: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .topLeading) {
                GardenPanoramaCanvas(
                    effectiveDays: store.effectiveGardenDays,
                    activeChapterKey: chapter.key,
                    isWilted: store.isWilted,
                    waterBurstTrigger: waterBurstCount
                )
                .frame(maxWidth: .infinity)
                .frame(height: isRegular ? 225 : 185)
                .contentShape(Rectangle())
                .onTapGesture {
                    waterBurstCount += 1
                }

                if store.profile.previewDayOffset > 0 {
                    Text("PREVIEW · +\(Int(store.profile.previewDayOffset))D")
                        .font(.system(.caption2, design: .monospaced).weight(.bold))
                        .foregroundStyle(.black)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(CRTheme.amber, in: Capsule())
                        .padding(.top, 10)
                        .padding(.leading, 12)
                }
            }

            Divider()

            HStack(spacing: 8) {
                Text("Your Living Sanctuary")
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                Spacer(minLength: 6)
                Text("\(store.completedChapterCount) / \(GardenCatalog.chapters.count) COMPLETE")
                    .font(.system(.caption, design: .monospaced).weight(.bold))
                    .foregroundStyle(CRTheme.emerald)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(store.isWilted ? CRTheme.amber.opacity(0.65) : Color.primary.opacity(0.06), lineWidth: 1)
        )
    }

    // MARK: - Adaptive 7-Stage Garden Roadmap

    private var roadmapSection: some View {
        let cols = isRegular
            ? [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]
            : [GridItem(.flexible())]

        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("GARDEN_ROADMAP")
                    .font(.system(.caption, design: .monospaced).weight(.bold))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Spacer()
                Text("DAY \(Int(store.effectiveGardenDays.rounded(.down)))")
                    .font(.system(.caption2, design: .monospaced).weight(.semibold))
                    .foregroundStyle(CRTheme.emerald)
                    .lineLimit(1)
            }
            .padding(.horizontal, 2)

            LazyVGrid(columns: cols, spacing: 10) {
                ForEach(GardenCatalog.chapters) { item in
                    chapterCard(item)
                }
            }
        }
    }

    private func chapterCard(_ item: GardenChapter) -> some View {
        let prog = store.progress(for: item)
        let pct = Int((prog * 100).rounded())
        let isDone = store.effectiveGardenDays >= item.endDay
        let isActive = !isDone && item.id == chapter.id

        let badgeText: String = isDone
            ? "GROWN ✓"
            : (isActive ? (store.isWilted ? "WILTED" : "\(pct)% GROWING") : "DAY \(Int(item.startDay))")
        let badgeBg: Color = isDone
            ? CRTheme.emerald
            : (isActive ? (store.isWilted ? CRTheme.amber : CRTheme.sky) : Color(.tertiarySystemGroupedBackground))
        let badgeFg: Color = isDone
            ? .white
            : (isActive ? (store.isWilted ? .black : .white) : .secondary)
        let meterColor: Color = isDone
            ? CRTheme.emerald
            : (isActive ? (store.isWilted ? CRTheme.amber : CRTheme.sky) : .secondary)

        return VStack(alignment: .leading, spacing: 9) {
            HStack(alignment: .top, spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(item.code) · D\(Int(item.startDay))–D\(Int(item.endDay))")
                        .font(.system(.caption2, design: .monospaced).weight(.semibold))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                    Text(item.name)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                }

                Spacer(minLength: 4)

                Text(badgeText)
                    .font(.system(.caption2, design: .monospaced).weight(.bold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                    .fixedSize(horizontal: true, vertical: false)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(badgeBg, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .foregroundStyle(badgeFg)
            }

            PixelSegmentedMeter(progress: prog, color: meterColor, segments: 14)

            Text(item.note)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(
                    isActive
                    ? (store.isWilted ? CRTheme.amber.opacity(0.75) : CRTheme.emerald.opacity(0.7))
                    : Color.primary.opacity(0.05),
                    lineWidth: isActive ? 1.5 : 1
                )
        )
    }

    // MARK: - Time-Travel Preview (0...730 Days)

    private var timeTravelCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("TIME_TRAVEL_PREVIEW")
                    .font(.system(.caption, design: .monospaced).weight(.bold))
                    .foregroundStyle(CRTheme.amber)
                Spacer()
                Text(store.profile.previewDayOffset > 0 ? "+\(Int(store.profile.previewDayOffset))D" : "LIVE")
                    .font(.system(.caption, design: .monospaced).weight(.bold))
                    .foregroundStyle(store.profile.previewDayOffset > 0 ? CRTheme.amber : .secondary)
            }

            Slider(value: $store.profile.previewDayOffset, in: 0...730, step: 1)
                .tint(CRTheme.amber)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(previewJumps, id: \.label) { jump in
                        let selected = Int(store.profile.previewDayOffset.rounded()) == Int(jump.days)
                        Button {
                            store.profile.previewDayOffset = jump.days
                        } label: {
                            Text(jump.label)
                                .font(.system(.caption2, design: .monospaced).weight(.bold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(
                                    selected ? CRTheme.amber : Color(.tertiarySystemGroupedBackground),
                                    in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                                )
                                .foregroundStyle(selected ? Color.black : .primary)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            HStack {
                Text("Scrub 0 to 730 days to test your entire 2-year garden and body clocks live.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)

                if store.profile.previewDayOffset > 0 {
                    Spacer(minLength: 8)
                    Button("Reset") {
                        store.profile.previewDayOffset = 0
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(CRTheme.amber)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    // MARK: - Compact Quit Profile Settings Card

    private var quitProfileCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("QUIT_PROFILE")
                .font(.system(.caption, design: .monospaced).weight(.bold))
                .foregroundStyle(CRTheme.emerald)

            VStack(spacing: 12) {
                DatePicker(
                    "Quit Date",
                    selection: $store.profile.quitDate,
                    in: ...Date()
                )
                .font(.subheadline)

                Divider()

                HStack {
                    Text("Nicotine Type")
                        .font(.subheadline)
                    Spacer()
                    Picker("Nicotine Type", selection: $store.profile.nicotineType) {
                        ForEach(NicotineType.allCases) { type in
                            Text(type.displayName).tag(type)
                        }
                    }
                    .pickerStyle(.menu)
                    .labelsHidden()
                    .tint(CRTheme.emerald)
                    .onChange(of: store.profile.nicotineType) { _, newType in
                        store.profile.unitsPerPackage = newType.defaultUnitsPerPackage
                        syncTextFields()
                    }
                }

                Divider()

                HStack {
                    Text(
                        store.profile.nicotineType == .vaping
                        ? "Pods / week"
                        : "\(store.profile.nicotineType.unitPlural.capitalized) / day"
                    )
                    .font(.subheadline)
                    Spacer()
                    TextField("12", text: $dailyText)
                        .focused($focusedField, equals: .daily)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .font(.system(.subheadline, design: .monospaced).weight(.semibold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .frame(width: 88)
                        .background(Color(.tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .onChange(of: dailyText) { _, val in
                            if let num = Double(val), num >= 0 {
                                store.profile.dailyUnits = store.profile.nicotineType == .vaping ? (num / 7.0) : num
                            }
                        }
                }

                Divider()

                HStack {
                    Text("Cost per \(store.profile.nicotineType.packageName)")
                        .font(.subheadline)
                    Spacer()
                    HStack(spacing: 4) {
                        Text("$")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        TextField("10.50", text: $costText)
                            .focused($focusedField, equals: .cost)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .font(.system(.subheadline, design: .monospaced).weight(.semibold))
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .frame(width: 96)
                    .background(Color(.tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .onChange(of: costText) { _, val in
                        if let num = Double(val), num >= 0 {
                            store.profile.costPerPackage = num
                        }
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    // MARK: - Honest Slip & Past Attempts Card

    private var slipAndResetCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("HONEST_TRACKING")
                    .font(.system(.caption, design: .monospaced).weight(.bold))
                    .foregroundStyle(.secondary)
                Spacer()
                Text("ATTEMPT #\(store.profile.totalAttempts)")
                    .font(.system(.caption2, design: .monospaced).weight(.semibold))
                    .foregroundStyle(CRTheme.emerald)
            }

            if store.profile.bestStreakSeconds > 0 {
                HStack {
                    Text("Best Previous Streak")
                        .font(.subheadline)
                    Spacer()
                    Text(QuitStats.formatCompactDuration(minutes: store.profile.bestStreakSeconds / 60.0))
                        .font(.system(.subheadline, design: .monospaced).weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(Color(.tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            }

            Button {
                showingSlipSheet = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.bubble")
                        .font(.subheadline.weight(.semibold))
                    Text("Log a Slip or Start Fresh")
                        .font(.subheadline.weight(.semibold))
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .opacity(0.65)
                }
                .foregroundStyle(CRTheme.amber)
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
                .background(CRTheme.amber.opacity(0.14), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .buttonStyle(.plain)

            Text("Quick Slip wilts your newest plant 24h instead of erasing your garden.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func syncTextFields() {
        let displayDaily = store.profile.nicotineType == .vaping
            ? store.profile.dailyUnits * 7.0
            : store.profile.dailyUnits
        dailyText = String(format: "%.1f", displayDaily)
        costText = String(format: "%.2f", store.profile.costPerPackage)
    }
}
