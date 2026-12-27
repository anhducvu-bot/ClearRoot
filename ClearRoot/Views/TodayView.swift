import SwiftUI

struct TodayView: View {
    @EnvironmentObject private var store: QuitStore
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    @Binding var selectedTab: AppTab

    @State private var showingCravingRescue = false
    @State private var showingSlipSheet = false
    @State private var waterBurstCount = 0

    private var stats: QuitStats { store.stats }
    private var chapter: GardenChapter { store.currentChapter }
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
                        // iPhone Duo 7.6" Inner Display: Balanced 2-Column Layout
                        HStack(alignment: .top, spacing: 14) {
                            VStack(spacing: 12) {
                                heroGardenCard(centerSize: 114)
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
                        // iPhone Duo 5.4" Outer Display & Standard iPhone: Clean Balanced Column
                        VStack(spacing: 12) {
                            heroGardenCard(centerSize: 104)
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
                // Both icon + title provided so iOS 27 iPhone Duo places them cleanly in the right-edge vertical bar.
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

    // MARK: - Hero Living Garden Card (3 Rings · Panoramic Garden · Untruncated Note · Water CTA)

    private func heroGardenCard(centerSize: CGFloat) -> some View {
        let moneyPct = min(1.0, stats.moneySaved / max(1.0, store.profile.rewardCost))
        let progPct = store.currentChapterProgress
        let wilted = store.isWilted
        let checkedIn = store.isCheckedInToday
        let sideRingDiameter: CGFloat = isRegularWidth ? 72 : 66

        let buttonTitle: String = wilted
            ? "Revive Garden · Back on Track"
            : (checkedIn ? "Day \(stats.wholeDays) Locked Clean" : "Clean Today · Water Garden")
        let buttonBadge: String = wilted
            ? "24H CARE"
            : (checkedIn ? "CHECKED IN ✓" : "DAY \(String(format: "%02d", stats.wholeDays))")
        let buttonIcon: String = wilted
            ? "arrow.clockwise"
            : (checkedIn ? "checkmark.circle.fill" : "sparkles")

        return VStack(spacing: 0) {
            // Top: Stage badge + active plant name + 3 rings
            VStack(spacing: 12) {
                HStack(spacing: 8) {
                    Text("\(chapter.code)/\(GardenCatalog.chapters.count)")
                        .font(.system(.caption2, design: .monospaced).weight(.semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color(.tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                        .foregroundStyle(.secondary)

                    Spacer(minLength: 6)

                    Text(wilted ? "NEEDS 24H CARE" : chapter.name.uppercased())
                        .font(.system(.caption2, design: .monospaced).weight(.bold))
                        .foregroundStyle(wilted ? CRTheme.amber : CRTheme.emerald)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                }

                HStack(spacing: 8) {
                    Button {
                        selectedTab = .impact
                    } label: {
                        MetricRingView(
                            progress: stats.expectedLifeProgress,
                            color: CRTheme.sky,
                            valueText: QuitStats.formatLifeYears(stats.expectedLifeYears),
                            label: "Life Back",
                            diameter: sideRingDiameter
                        )
                    }
                    .buttonStyle(.plain)
                    .frame(maxWidth: .infinity)

                    // Center Progress Ring wrapping Active Specimen Portrait (tapping opens Garden)
                    Button {
                        selectedTab = .garden
                    } label: {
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

                                ActiveSpecimenPortraitCanvas(
                                    chapterKey: chapter.key,
                                    chapterProgress: progPct,
                                    effectiveDays: store.effectiveGardenDays,
                                    isWilted: wilted
                                )
                                .frame(width: centerSize - 16, height: centerSize - 16)
                                .clipShape(Circle())
                            }
                            .frame(width: centerSize, height: centerSize)

                            Text(wilted ? "WILTED · 24H" : "PROGRESS · \(Int((progPct * 100).rounded()))%")
                                .font(.system(.caption2, design: .monospaced).weight(.semibold))
                                .foregroundStyle(wilted ? CRTheme.amber : .secondary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.85)
                        }
                    }
                    .buttonStyle(.plain)
                    .frame(maxWidth: .infinity)

                    Button {
                        selectedTab = .impact
                    } label: {
                        MetricRingView(
                            progress: moneyPct,
                            color: CRTheme.amber,
                            valueText: QuitStats.formatCompactMoney(stats.moneySaved),
                            label: "Saved",
                            diameter: sideRingDiameter
                        )
                    }
                    .buttonStyle(.plain)
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(16)
            .background(DotGridBackground())

            Divider()

            // Middle: Full-width tappable Panoramic Living Pixel Garden
            Button {
                selectedTab = .garden
            } label: {
                ZStack(alignment: .topTrailing) {
                    GardenPanoramaCanvas(
                        effectiveDays: store.effectiveGardenDays,
                        activeChapterKey: chapter.key,
                        isWilted: wilted,
                        waterBurstTrigger: waterBurstCount
                    )
                    .frame(maxWidth: .infinity)
                    .frame(height: isRegularWidth ? 142 : 126)

                    Text("Garden ›")
                        .font(.system(.caption2, design: .monospaced).weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(Color.black.opacity(0.45), in: Capsule())
                        .padding(.top, 8)
                        .padding(.trailing, 10)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Divider()

            // Bottom: Full untruncated chapter note + prominent aesthetic full-width Water Garden CTA
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(wilted ? "\(chapter.name) · Wilted" : "Now Growing: \(chapter.name)")
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)

                    Text(
                        wilted
                        ? "One slip never erases your garden. Stay clean 24h and revive your newest plant."
                        : chapter.note
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                }

                Button {
                    waterBurstCount += 1
                    store.checkInCleanToday()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: buttonIcon)
                            .font(.subheadline.weight(.semibold))
                        Text(buttonTitle)
                            .font(.subheadline.weight(.semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.88)
                        Spacer(minLength: 4)
                        Text(buttonBadge)
                            .font(.system(.caption2, design: .monospaced).weight(.bold))
                            .opacity(0.88)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 13)
                    .frame(maxWidth: .infinity)
                    .background {
                        if wilted {
                            LinearGradient(
                                colors: [CRTheme.amber, Color(red: 0.85, green: 0.47, blue: 0.02)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        } else if checkedIn {
                            CRTheme.emerald.opacity(0.14)
                        } else {
                            LinearGradient(
                                colors: [CRTheme.emerald, Color(red: 0.02, green: 0.59, blue: 0.41)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        }
                    }
                    .foregroundStyle(wilted ? Color.black : (checkedIn ? CRTheme.emerald : Color.white))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(checkedIn ? CRTheme.emerald.opacity(0.35) : Color.clear, lineWidth: 1)
                    )
                    .shadow(
                        color: checkedIn ? .clear : (wilted ? CRTheme.amber.opacity(0.28) : CRTheme.emerald.opacity(0.28)),
                        radius: 10,
                        y: 4
                    )
                }
                .buttonStyle(.plain)
            }
            .padding(16)
        }
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(wilted ? CRTheme.amber.opacity(0.65) : Color.primary.opacity(0.06), lineWidth: 1)
        )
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
                        .fixedSize(horizontal: false, vertical: true)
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
        let allClocks = BodyRenewalData.renewalClocks
        let incomplete = allClocks.filter { clock in
            let hours = clock.id == "nicotine_zero" ? stats.detoxHoursElapsed : elapsedHours
            let done = clock.isComplete(elapsedHours: hours) && !(clock.id == "nicotine_zero" && store.isWilted)
            return !done
        }
        let featured: [BodyClock] = incomplete.count >= 4
            ? Array(incomplete.prefix(4))
            : Array(allClocks.suffix(min(4, allClocks.count)))

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("BIO_CLOCKS")
                    .font(.system(.caption, design: .monospaced).weight(.bold))
                Spacer()
                Button {
                    selectedTab = .body
                } label: {
                    Text("All \(allClocks.count) ›")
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
