import SwiftUI

struct TodayView: View {
    @EnvironmentObject private var store: QuitStore
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    @Binding var selectedTab: AppTab

    @State private var showingCravingRescue = false
    @State private var showingSlipSheet = false
    @State private var showingHarvestSheet = false
    @State private var waterBurstCount = 0

    private var stats: QuitStats { store.stats }
    private var plant: PlantSpecies { store.activePlant }
    private var stage: PlantStage { store.currentPlantStage }
    private var todayCard: DailyBodyCard { store.todayBodyCard }
    private var isRegularWidth: Bool { horizontalSizeClass == .regular }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    if store.profile.previewDayOffset > 0 {
                        previewBanner
                    }

                    if isRegularWidth {
                        // iPhone Duo 7.6" Inner Display: Balanced 2-Column Apple + Nerdy Pixel Layout
                        HStack(alignment: .top, spacing: 14) {
                            VStack(spacing: 12) {
                                heroTrioCard(centerSize: 124)
                                bioTelemetryStrip
                                cleanStreakMatrixCard
                            }
                            .frame(maxWidth: .infinity)

                            VStack(spacing: 12) {
                                bodyDispatchCard(showFunFact: true)
                                compactBioClocksCard
                            }
                            .frame(maxWidth: .infinity)
                        }
                    } else {
                        // iPhone Duo 5.4" Outer Display & Standard iPhone: Balanced Compact Column
                        VStack(spacing: 12) {
                            heroTrioCard(centerSize: 110)
                            bioTelemetryStrip
                            bodyDispatchCard(showFunFact: true)
                            cleanStreakMatrixCard
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Today")
            .toolbar {
                // Both icon + title provided so iOS 27 iPhone Duo places them cleanly in the right-edge vertical bar!
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingCravingRescue = true
                    } label: {
                        Label("Craving Rescue", systemImage: "wind")
                    }
                    .tint(CRTheme.emerald)
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingSlipSheet = true
                    } label: {
                        Label("Log Slip", systemImage: "exclamationmark.bubble")
                    }
                }
            }
            .sheet(isPresented: $showingCravingRescue) {
                CravingRescueView()
                    .environmentObject(store)
            }
            .sheet(isPresented: $showingSlipSheet) {
                SlipCheckInSheet()
                    .environmentObject(store)
            }
            .sheet(isPresented: $showingHarvestSheet) {
                HarvestPlantSheet()
                    .environmentObject(store)
            }
        }
    }

    // MARK: - Preview Banner

    private var previewBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: "eye.fill")
                .foregroundStyle(CRTheme.amber)
            Text("PREVIEW: +\(Int(store.profile.previewDayOffset))D")
                .font(.system(.caption, design: .monospaced).weight(.semibold))
            Spacer()
            Button("Reset") {
                store.profile.previewDayOffset = 0
            }
            .font(.caption.weight(.semibold))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .background(CRTheme.amber.opacity(0.15), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    // MARK: - Hero Trio Card (Life Back · Center Pixel Tree Progress · Saved)

    private func heroTrioCard(centerSize: CGFloat) -> some View {
        let lifePct = min(1.0, stats.lifeMinutesReclaimed / (30.0 * max(1.0, store.profile.dailyUnits) * store.profile.nicotineType.estimatedLifeMinutesPerUnit))
        let moneyPct = min(1.0, stats.moneySaved / max(1.0, store.profile.rewardCost))
        let progPct = store.currentPlantProgress
        let wilted = store.isWilted
        let checkedIn = store.isCheckedInToday

        let buttonTitle: String = wilted ? "REVIVE PLANT" : (checkedIn ? "CHECKED IN ✓" : "CLEAN TODAY")
        let buttonBg: Color = wilted ? CRTheme.amber : (checkedIn ? Color(.tertiarySystemGroupedBackground) : CRTheme.emerald)
        let buttonFg: Color = wilted ? Color.black : (checkedIn ? CRTheme.emerald : Color.white)

        return VStack(spacing: 0) {
            VStack(spacing: 12) {
                HStack {
                    Text("\(plant.codeName) · STG 0\(stage.id)")
                        .font(.system(.caption2, design: .monospaced).weight(.semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color(.tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                        .foregroundStyle(.secondary)

                    Spacer()

                    Text(wilted ? "WILTED · 24H CARE" : stage.name.uppercased())
                        .font(.system(.caption2, design: .monospaced).weight(.bold))
                        .foregroundStyle(wilted ? CRTheme.amber : CRTheme.emerald)
                }

                HStack(spacing: 8) {
                    Button {
                        selectedTab = .impact
                    } label: {
                        MetricRingView(
                            progress: lifePct,
                            color: CRTheme.sky,
                            valueText: QuitStats.formatCompactDuration(minutes: stats.lifeMinutesReclaimed),
                            label: "Life Back"
                        )
                    }
                    .buttonStyle(.plain)
                    .frame(maxWidth: .infinity)

                    // Center Progress Ring wrapping live growing Pixel Tree / Plant
                    VStack(spacing: 6) {
                        ZStack {
                            Circle()
                                .stroke(Color.primary.opacity(0.08), lineWidth: 6.5)

                            Circle()
                                .trim(from: 0, to: max(0.04, progPct))
                                .stroke(
                                    wilted ? CRTheme.amber : CRTheme.emerald,
                                    style: StrokeStyle(lineWidth: 6.5, lineCap: .round)
                                )
                                .rotationEffect(.degrees(-90))
                                .animation(.easeOut(duration: 0.45), value: progPct)

                            PixelPlantCanvas(
                                speciesID: plant.id,
                                progress: progPct,
                                isWilted: wilted,
                                waterBurstTrigger: waterBurstCount
                            )
                            .frame(width: centerSize - 16, height: centerSize - 16)
                            .clipShape(Circle())
                        }
                        .frame(width: centerSize, height: centerSize)

                        Text(wilted ? "WILTED · 24H" : "PROGRESS · \(Int((progPct * 100).rounded()))%")
                            .font(.system(.caption2, design: .monospaced).weight(.semibold))
                            .foregroundStyle(wilted ? CRTheme.amber : .secondary)
                    }
                    .frame(maxWidth: .infinity)

                    Button {
                        selectedTab = .impact
                    } label: {
                        MetricRingView(
                            progress: moneyPct,
                            color: CRTheme.amber,
                            valueText: QuitStats.formatCompactMoney(stats.moneySaved),
                            label: "Saved"
                        )
                    }
                    .buttonStyle(.plain)
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(16)
            .background(DotGridBackground())

            Divider()

            HStack(spacing: 12) {
                Text(wilted ? "One slip does not erase your roots. Revive when back on track." : stage.summary)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)

                Spacer(minLength: 4)

                Button {
                    waterBurstCount += 1
                    store.checkInCleanToday()
                } label: {
                    Text(buttonTitle)
                        .font(.system(.caption, design: .monospaced).weight(.bold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(buttonBg, in: Capsule())
                        .foregroundStyle(buttonFg)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)

            if store.isPlantHarvestReady {
                Button {
                    showingHarvestSheet = true
                } label: {
                    Label("Harvest \(plant.commonName) & Plant Next", systemImage: "sparkles")
                        .font(.caption.weight(.bold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                }
                .buttonStyle(.borderedProminent)
                .tint(CRTheme.emerald)
                .padding([.horizontal, .bottom], 14)
            }
        }
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(wilted ? CRTheme.amber.opacity(0.65) : Color.primary.opacity(0.06), lineWidth: 1)
        )
    }

    // MARK: - Bio-Telemetry 3-Pill Strip

    private var bioTelemetryStrip: some View {
        let nic = stats.nicotinePercentString
        let next = store.nextMilestoneSummary

        return HStack(spacing: 8) {
            telemetryCell(
                label: "NICOTINE",
                value: nic,
                valueColor: nic == "0.0%" ? CRTheme.emerald : CRTheme.amber
            )

            telemetryCell(
                label: "SKIPPED",
                value: "\(Int(stats.unitsAvoided.rounded(.down)))",
                valueColor: .primary
            )

            Button {
                selectedTab = .body
            } label: {
                VStack(alignment: .leading, spacing: 3) {
                    Text("NEXT · \(next.remaining)")
                        .font(.system(.caption2, design: .monospaced).weight(.medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                    Text(next.name)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(CRTheme.sky)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 11)
                .padding(.vertical, 10)
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .buttonStyle(.plain)
        }
    }

    private func telemetryCell(label: String, value: String, valueColor: Color) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label)
                .font(.system(.caption2, design: .monospaced).weight(.medium))
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Text(value)
                .font(.system(.subheadline, design: .monospaced).weight(.bold))
                .foregroundStyle(valueColor)
                .monospacedDigit()
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 11)
        .padding(.vertical, 10)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    // MARK: - Body Dispatch Card with Pixel Organ Sprite

    private func bodyDispatchCard(showFunFact: Bool) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(Color(.tertiarySystemGroupedBackground))
                        .frame(width: 30, height: 30)
                    PixelSpriteIcon(kind: PixelSpriteKind.forDay(stats.wholeDays), color: CRTheme.emerald, size: 16)
                }

                VStack(alignment: .leading, spacing: 1) {
                    Text("BODY_LOG · DAY \(String(format: "%02d", stats.wholeDays))")
                        .font(.system(.caption2, design: .monospaced).weight(.bold))
                        .foregroundStyle(CRTheme.emerald)
                    Text(todayCard.headline)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                }

                Spacer()

                Button {
                    selectedTab = .body
                } label: {
                    Text("More ›")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                }
            }

            Text(todayCard.bodyChange)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            if showFunFact {
                HStack(alignment: .top, spacing: 4) {
                    Text("FACT //")
                        .font(.system(.caption2, design: .monospaced).weight(.bold))
                        .foregroundStyle(CRTheme.amber)
                    Text(todayCard.funFact)
                        .font(.caption)
                        .foregroundStyle(.primary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    // MARK: - 7-Day GitHub-Style Pixel Clean Streak Matrix

    private var cleanStreakMatrixCard: some View {
        let startDay = max(0, stats.wholeDays - 6)
        let slips = store.slipDayIndices

        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("CLEAN_STREAK")
                    .font(.system(.caption, design: .monospaced).weight(.bold))
                Spacer()
                Text(store.isWilted ? "SLIP LOGGED" : "ATTEMPT #\(store.profile.totalAttempts)")
                    .font(.system(.caption2, design: .monospaced).weight(.semibold))
                    .foregroundStyle(store.isWilted ? CRTheme.amber : CRTheme.emerald)
            }

            HStack(spacing: 6) {
                ForEach(0..<7, id: \.self) { offset in
                    let dayNum = startDay + offset
                    let isToday = dayNum == stats.wholeDays
                    let slipped = slips.contains(dayNum)
                    let checkedIn = store.profile.checkedInDayIndices.contains(dayNum)
                    let passiveClean = !slipped && dayNum < stats.wholeDays

                    VStack(spacing: 4) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                .fill(
                                    slipped ? CRTheme.amber :
                                    (checkedIn ? CRTheme.emerald :
                                    (passiveClean ? CRTheme.emerald.opacity(0.32) : Color(.tertiarySystemGroupedBackground)))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                                        .stroke(isToday && !slipped ? CRTheme.emerald : Color.clear, lineWidth: 1.5)
                                )
                                .aspectRatio(1, contentMode: .fit)

                            if slipped {
                                Text("!")
                                    .font(.system(.caption, design: .monospaced).weight(.bold))
                                    .foregroundStyle(.black)
                            } else if checkedIn {
                                Text("✓")
                                    .font(.system(.caption, design: .monospaced).weight(.bold))
                                    .foregroundStyle(.white)
                            } else if passiveClean {
                                Circle()
                                    .fill(CRTheme.emerald)
                                    .frame(width: 5, height: 5)
                            } else if isToday {
                                Circle()
                                    .fill(CRTheme.emerald.opacity(0.6))
                                    .frame(width: 4, height: 4)
                            }
                        }

                        Text("D\(dayNum)")
                            .font(.system(.caption2, design: .monospaced))
                            .foregroundStyle(isToday ? .primary : .secondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    // MARK: - Inner Display Right-Column Compact Bio-Clocks

    private var compactBioClocksCard: some View {
        let elapsedHours = stats.elapsedSeconds / 3_600.0
        let featured = Array(BodyRenewalData.renewalClocks.prefix(4))

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("BIO_CLOCKS")
                    .font(.system(.caption, design: .monospaced).weight(.bold))
                Spacer()
                Button {
                    selectedTab = .body
                } label: {
                    Text("All ›")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(CRTheme.emerald)
                }
            }

            ForEach(featured) { clock in
                let hours = clock.id == "nicotine_zero" ? stats.detoxHoursElapsed : elapsedHours
                let prog = clock.progress(elapsedHours: hours)
                let done = clock.isComplete(elapsedHours: hours) && !(clock.id == "nicotine_zero" && store.isWilted)

                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        Text(clock.shortTitle)
                            .font(.caption.weight(.medium))
                        Spacer()
                        Text(done ? "DONE" : "\(Int((prog * 100).rounded()))%")
                            .font(.system(.caption2, design: .monospaced).weight(.semibold))
                            .foregroundStyle(done ? CRTheme.emerald : .secondary)
                    }
                    PixelSegmentedMeter(progress: done ? 1.0 : prog, color: done ? CRTheme.emerald : CRTheme.sky, segments: 14)
                }
            }
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

// MARK: - Harvest Sheet

private struct HarvestPlantSheet: View {
    @EnvironmentObject private var store: QuitStore
    @Environment(\.dismiss) private var dismiss
    @State private var nextPlant: PlantSpeciesID = .sunflower

    var body: some View {
        NavigationStack {
            VStack(spacing: 18) {
                Image(systemName: "trophy.fill")
                    .font(.system(size: 48))
                    .foregroundStyle(CRTheme.amber)
                    .padding(.top, 12)

                Text("Harvest Ready!")
                    .font(.title2.weight(.bold))

                Text("Your \(store.activePlant.commonName) hit full maturity! Save it to your Greenhouse and plant your next specimen—your clean streak stays untouched.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                VStack(spacing: 10) {
                    ForEach(PlantCatalog.all) { species in
                        Button {
                            nextPlant = species.id
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(species.commonName)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(.primary)
                                    Text(species.idealGoalLabel)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: nextPlant == species.id ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(nextPlant == species.id ? CRTheme.emerald : .secondary)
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
                .tint(CRTheme.emerald)
                .padding([.horizontal, .bottom])
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Label("Later", systemImage: "xmark")
                    }
                }
            }
        }
    }
}
