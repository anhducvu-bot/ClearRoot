import SwiftUI
import UIKit

// MARK: - Clean Apple × Nerdy Pixel Design Tokens

enum CRTheme {
    static let emerald = Color(red: 0.063, green: 0.725, blue: 0.506)
    static let sky = Color(red: 0.220, green: 0.741, blue: 0.973)
    static let amber = Color(red: 0.984, green: 0.749, blue: 0.141)
    static let rose = Color(red: 0.984, green: 0.443, blue: 0.522)
}

// MARK: - Subtle Dotted Specimen Grid Background

struct DotGridBackground: View {
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        Canvas { context, size in
            let step: CGFloat = 12
            let dotColor = scheme == .dark ? Color.white.opacity(0.06) : Color.black.opacity(0.06)
            var y: CGFloat = 6
            while y < size.height {
                var x: CGFloat = 6
                while x < size.width {
                    context.fill(Path(CGRect(x: x, y: y, width: 1.5, height: 1.5)), with: .color(dotColor))
                    x += step
                }
                y += step
            }
        }
    }
}

// MARK: - Segmented Pixel LED Meter

struct PixelSegmentedMeter: View {
    let progress: Double
    let color: Color
    var segments: Int = 14
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let clamped = min(1.0, max(0.0, progress))
        let litCount = Int((clamped * Double(segments)).rounded())
        let track = scheme == .dark ? Color.white.opacity(0.09) : Color.black.opacity(0.07)

        HStack(spacing: 3) {
            ForEach(0..<segments, id: \.self) { idx in
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(idx < litCount ? color : track)
                    .frame(height: 6)
            }
        }
    }
}

// MARK: - Crisp Circular Metric Ring (Life Back / Saved)

struct MetricRingView: View {
    let progress: Double
    let color: Color
    let valueText: String
    let label: String
    var diameter: CGFloat = 70
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let track = scheme == .dark ? Color.white.opacity(0.09) : Color.black.opacity(0.07)
        let clamped = max(0.04, min(1.0, progress))

        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .stroke(track, lineWidth: 6)

                Circle()
                    .trim(from: 0, to: clamped)
                    .stroke(color, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.easeOut(duration: 0.45), value: clamped)

                Text(valueText)
                    .font(.system(.subheadline, design: .monospaced).weight(.semibold))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(width: diameter, height: diameter)

            Text(label)
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - 10x8 Pixel Organ Sprites

enum PixelSpriteKind {
    case heart, lungs, brain, leaf, spark

    var rows: [String] {
        switch self {
        case .heart:
            return ["..xx..xx..", ".xxxx.xxx.", "xxxxxxxxxx", "xxxxxxxxxx", ".xxxxxxxx.", "..xxxxxx..", "...xxxx...", "....xx...."]
        case .lungs:
            return ["....xx....", ".xx.xx.xx.", "xxxxxxxxxx", "xxxx..xxxx", "xxxx..xxxx", "xxxx..xxxx", "xxx....xxx", ".xx....xx."]
        case .brain:
            return ["..xxxxxx..", ".xxxxxxxx.", "xxx.xx.xxx", "xxxxxxxxxx", "xx.xxxx.xx", ".xxxxxxxx.", "..xx..xx..", "...xxxx..."]
        case .leaf:
            return ["......xxxx", "....xxxxxx", "...xxxx.xx", "..xxx.xxxx", ".xxx.xxxx.", ".xx.xxxx..", "xx.xxx....", "x........."]
        case .spark:
            return ["....xx....", "....xx....", "..x.xx.x..", "xxxxxxxxxx", "xxxxxxxxxx", "..x.xx.x..", "....xx....", "....xx...."]
        }
    }

    static func forDay(_ day: Int) -> PixelSpriteKind {
        if day >= 90 { return .brain }
        if day >= 60 { return .lungs }
        if day >= 28 { return .spark }
        if day >= 10 { return .leaf }
        if day >= 3 { return .spark }
        if day >= 1 { return .lungs }
        return .heart
    }
}

struct PixelSpriteIcon: View {
    let kind: PixelSpriteKind
    var color: Color = CRTheme.emerald
    var size: CGFloat = 16

    var body: some View {
        Canvas { context, canvasSize in
            let rows = kind.rows
            let cols = 10
            let cellW = canvasSize.width / CGFloat(cols)
            let cellH = canvasSize.height / CGFloat(rows.count)
            for (y, row) in rows.enumerated() {
                for (x, ch) in row.enumerated() where ch == "x" {
                    let rect = CGRect(
                        x: CGFloat(x) * cellW,
                        y: CGFloat(y) * cellH,
                        width: cellW + 0.3,
                        height: cellH + 0.3
                    )
                    context.fill(Path(rect), with: .color(color))
                }
            }
        }
        .frame(width: size, height: size * 0.8)
    }
}

// MARK: - Crisp 72x72 Pixel Tree / Plant Canvas (Healthy & Wilted)

struct PixelPlantCanvas: View {
    let speciesID: PlantSpeciesID
    let progress: Double
    let isWilted: Bool
    let waterBurstTrigger: Int

    @Environment(\.colorScheme) private var scheme
    @State private var waterEndTime: Date = .distantPast

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 24.0)) { timeline in
            let now = timeline.date
            let t = now.timeIntervalSinceReferenceDate
            let isWatering = now < waterEndTime

            Canvas { context, size in
                let grid: CGFloat = 72
                let sx = size.width / grid
                let sy = size.height / grid
                let dark = scheme == .dark
                let prog = min(1.0, max(0.0, progress))
                let cx = 36

                func px(_ x: Int, _ y: Int, _ w: Int, _ h: Int, _ color: Color) {
                    let r = CGRect(
                        x: CGFloat(x) * sx,
                        y: CGFloat(y) * sy,
                        width: CGFloat(w) * sx + 0.4,
                        height: CGFloat(h) * sy + 0.4
                    )
                    context.fill(Path(r), with: .color(color))
                }

                // Sky & atmospheric mood
                if isWilted {
                    px(0, 0, 72, 32, dark ? Color(red: 0.12, green: 0.13, blue: 0.16) : Color(red: 0.80, green: 0.84, blue: 0.88))
                    px(0, 32, 72, 24, dark ? Color(red: 0.15, green: 0.16, blue: 0.20) : Color(red: 0.89, green: 0.91, blue: 0.94))
                    let clX = 24 + Int((sin(t * 1.2) * 2.0).rounded())
                    px(clX + 4, 9, 16, 5, Color(red: 0.58, green: 0.64, blue: 0.72))
                    px(clX, 12, 24, 5, Color(red: 0.39, green: 0.45, blue: 0.55))
                    for i in 0..<3 {
                        let dy = 18 + ((Int(t * 18) + i * 9) % 24)
                        px(clX + 4 + i * 7, dy, 1, 3, Color(red: 0.58, green: 0.77, blue: 0.99))
                    }
                } else {
                    px(0, 0, 72, 30, dark ? Color(red: 0.075, green: 0.094, blue: 0.141) : Color(red: 0.863, green: 0.933, blue: 0.969))
                    px(0, 30, 72, 26, dark ? Color(red: 0.098, green: 0.129, blue: 0.188) : Color(red: 0.918, green: 0.961, blue: 0.941))
                    if dark {
                        px(18, 14, 2, 2, sin(t * 2.5) > 0 ? Color(white: 0.9) : Color(white: 0.45))
                        px(52, 16, 2, 2, cos(t * 2.1) > 0 ? Color(red: 1.0, green: 0.94, blue: 0.54) : Color(white: 0.45))
                    } else {
                        px(50, 12, 6, 6, Color(red: 0.99, green: 0.90, blue: 0.54))
                        px(51, 11, 4, 8, Color(red: 0.99, green: 0.90, blue: 0.54))
                    }
                }

                // Ground mound
                px(0, 54, 72, 18, dark ? Color(red: 0.157, green: 0.125, blue: 0.098) : Color(red: 0.749, green: 0.647, blue: 0.533))
                px(12, 52, 48, 3, dark ? Color(red: 0.204, green: 0.165, blue: 0.129) : Color(red: 0.682, green: 0.573, blue: 0.455))

                let sway = isWilted ? 2 : Int((sin(t * 1.5) * (prog > 0.25 ? 1.0 : 0.0)).rounded())
                let baseY = 52

                let cDark = isWilted ? Color(red: 0.36, green: 0.36, blue: 0.22) : Color(red: 0.078, green: 0.325, blue: 0.176)
                let cMid  = isWilted ? Color(red: 0.48, green: 0.47, blue: 0.28) : Color(red: 0.082, green: 0.502, blue: 0.239)
                let cHi   = isWilted ? Color(red: 0.64, green: 0.62, blue: 0.38) : Color(red: 0.133, green: 0.773, blue: 0.369)
                let cTop  = isWilted ? Color(red: 0.77, green: 0.75, blue: 0.50) : Color(red: 0.290, green: 0.871, blue: 0.502)

                if prog < 0.03 {
                    px(cx - 2, baseY - 2, 5, 3, Color(red: 0.65, green: 0.49, blue: 0.32))
                    px(cx, baseY + 1, 1, 4, Color(red: 0.84, green: 0.76, blue: 0.62))
                    if prog > 0.008 {
                        px(cx, baseY - 5, 2, 2, cHi)
                    }
                } else {
                    switch speciesID {
                    case .oakTree:
                        let trunkH = max(6, Int(6 + prog * 26)) - (isWilted ? 2 : 0)
                        let trunkW = prog > 0.5 ? 5 : (prog > 0.2 ? 3 : 2)
                        for i in 0..<trunkH {
                            let tx = cx - (trunkW / 2) + (Double(i) > Double(trunkH) * 0.55 ? sway : 0)
                            px(tx, baseY - i, trunkW, 1, Color(red: 0.459, green: 0.310, blue: 0.200))
                            if trunkW >= 3 {
                                px(tx, baseY - i, 1, 1, Color(red: 0.620, green: 0.431, blue: 0.294))
                            }
                        }
                        if prog > 0.4 {
                            px(cx - 5, baseY - 1, 10, 2, Color(red: 0.459, green: 0.310, blue: 0.200))
                        }
                        let topX = cx + sway
                        let topY = baseY - trunkH + (isWilted ? 2 : 0)
                        if prog < 0.16 {
                            px(topX - 6, topY - 2, 6, 3, cMid)
                            px(topX + 1, topY - 4, 6, 3, cHi)
                        } else {
                            let r = Int(5 + prog * 14)
                            px(topX - r - 1, topY - Int(Double(r) * 0.8), (r + 1) * 2, Int(Double(r) * 1.25), cDark)
                            px(topX - r + 1, topY - Int(Double(r) * 1.2), (r - 1) * 2, Int(Double(r) * 1.35), cMid)
                            px(topX - Int(Double(r) * 0.72), topY - Int(Double(r) * 1.35), Int(Double(r) * 1.44), Int(Double(r) * 0.95), cHi)
                            px(topX - Int(Double(r) * 0.45), topY - Int(Double(r) * 1.2), Int(Double(r) * 0.65), Int(Double(r) * 0.4), cTop)
                            if !isWilted && prog > 0.72 {
                                px(topX - 7, topY - 8, 2, 2, Color(red: 0.99, green: 0.88, blue: 0.28))
                                px(topX + 5, topY - 12, 2, 2, Color(red: 0.99, green: 0.88, blue: 0.28))
                            }
                        }

                    case .sunflower:
                        let h = max(6, Int(6 + prog * 31)) - (isWilted ? 3 : 0)
                        for i in 0..<h {
                            px(cx - 1 + (Double(i) > Double(h) * 0.5 ? sway : 0), baseY - i, 2, 1, cMid)
                        }
                        let tx = cx + sway
                        let ty = baseY - h
                        if prog > 0.2 {
                            px(cx - 8, baseY - Int(Double(h) * 0.45), 7, 3, cHi)
                            px(cx + 2, baseY - Int(Double(h) * 0.62), 7, 3, cMid)
                        }
                        if prog >= 0.65 {
                            let bloom = min(1.0, (prog - 0.65) / 0.3)
                            let r = Int(4 + bloom * 5)
                            let pOuter = isWilted ? Color(red: 0.63, green: 0.38, blue: 0.03) : Color(red: 0.96, green: 0.62, blue: 0.04)
                            let pInner = isWilted ? Color(red: 0.79, green: 0.54, blue: 0.02) : Color(red: 0.99, green: 0.88, blue: 0.28)
                            px(tx - r - 3, ty - 2, (r + 3) * 2, 5, pOuter)
                            px(tx - 2, ty - r - 3, 5, (r + 3) * 2, pOuter)
                            px(tx - r - 1, ty - r - 1, (r + 1) * 2, (r + 1) * 2, pInner)
                            px(tx - r + 1, ty - r + 1, (r - 1) * 2, (r - 1) * 2, Color(red: 0.36, green: 0.20, blue: 0.09))
                        } else {
                            px(tx - 3, ty - 3, 6, 4, cHi)
                        }

                    case .cherryTomato:
                        let h = max(6, Int(6 + prog * 26)) - (isWilted ? 2 : 0)
                        for i in 0..<h {
                            px(cx - 1 + (Double(i) > Double(h) * 0.5 ? sway : 0), baseY - i, 2, 1, cMid)
                        }
                        let r = Int(4 + prog * 10)
                        px(cx + sway - r, baseY - h - 2, r * 2, r + 4, cMid)
                        px(cx + sway - Int(Double(r) * 0.65), baseY - h - 4, Int(Double(r) * 1.3), Int(Double(r) * 0.75), cHi)
                        if prog > 0.72 {
                            let fc = prog > 0.86 ? Color(red: 0.94, green: 0.27, blue: 0.27) : Color(red: 0.52, green: 0.80, blue: 0.09)
                            px(cx - 6, baseY - h + 4, 4, 4, fc)
                            px(cx + 3, baseY - h + 8, 4, 4, fc)
                        } else if prog > 0.5 {
                            px(cx - 6, baseY - h + 4, 3, 3, Color(red: 0.98, green: 0.80, blue: 0.08))
                            px(cx + 4, baseY - h + 8, 3, 3, Color(red: 0.98, green: 0.80, blue: 0.08))
                        }

                    case .basil:
                        let h = max(6, Int(6 + prog * 22)) - (isWilted ? 2 : 0)
                        for i in 0..<h {
                            px(cx - 1 + (Double(i) > Double(h) * 0.5 ? sway : 0), baseY - i, 2, 1, cMid)
                        }
                        let r = Int(5 + prog * 11)
                        px(cx + sway - r, baseY - h - 3, r * 2, r + 3, cMid)
                        px(cx + sway - Int(Double(r) * 0.65), baseY - h - 5, Int(Double(r) * 1.3), Int(Double(r) * 0.75), cTop)
                    }
                }

                // Floating pixel firefly / pollen speck on thriving plants
                if !isWilted && prog > 0.15 {
                    let fx = cx + Int((cos(t * 1.9) * 16.0).rounded())
                    let fy = 28 + Int((sin(t * 2.7) * 7.0).rounded())
                    px(fx, fy, 2, 2, dark ? Color(red: 0.99, green: 0.88, blue: 0.28) : .white)
                }

                // Pixel watering drops burst
                if isWatering {
                    for i in 0..<6 {
                        let dy = 10 + ((Int(t * 32) + i * 8) % 38)
                        px(cx - 10 + i * 4, dy, 2, 3, CRTheme.sky)
                    }
                }
            }
        }
        .onChange(of: waterBurstTrigger) { _, _ in
            waterEndTime = Date().addingTimeInterval(1.4)
        }
    }
}

// MARK: - Full-Screen Robinhood-Style Pixel Fireworks Overlay

struct PixelFireworkParticle {
    let originNorm: CGPoint
    let velocity: CGVector
    let size: CGFloat
    let color: Color
    let delay: Double
    let duration: Double
}

struct PixelFireworksOverlay: View {
    let burstID: Int

    @State private var burstStart: Date = .distantPast
    @State private var particles: [PixelFireworkParticle] = []

    private let palette: [Color] = [
        CRTheme.emerald,
        Color(red: 0.20, green: 0.83, blue: 0.60),
        CRTheme.sky,
        CRTheme.amber,
        Color(red: 0.99, green: 0.88, blue: 0.28),
        Color(red: 0.96, green: 0.45, blue: 0.71),
        Color(red: 0.65, green: 0.55, blue: 0.98),
        .white
    ]

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { timeline in
            let elapsed = timeline.date.timeIntervalSince(burstStart)
            if elapsed >= 0 && elapsed < 2.2 && !particles.isEmpty {
                Canvas { context, size in
                    for p in particles {
                        let localT = elapsed - p.delay
                        guard localT > 0, localT < p.duration else { continue }
                        let frac = localT / p.duration
                        let alpha = max(0, 1.0 - frac * frac)
                        let drag = 1.0 - frac * 0.28
                        let x = p.originNorm.x * size.width + p.velocity.dx * localT * drag
                        let y = p.originNorm.y * size.height + p.velocity.dy * localT * drag + 165.0 * localT * localT

                        let rect = CGRect(x: x.rounded(), y: y.rounded(), width: p.size, height: p.size)
                        context.fill(Path(rect), with: .color(p.color.opacity(alpha)))

                        let trailX = (x - p.velocity.dx * 0.025).rounded()
                        let trailY = (y - p.velocity.dy * 0.025).rounded()
                        context.fill(Path(CGRect(x: trailX, y: trailY, width: 2.5, height: 2.5)), with: .color(p.color.opacity(alpha * 0.6)))
                    }
                }
                .allowsHitTesting(false)
            }
        }
        .onChange(of: burstID) { _, newValue in
            guard newValue > 0 else { return }
            launchFireworks()
        }
    }

    private func launchFireworks() {
        let centers: [CGPoint] = [
            CGPoint(x: 0.48, y: 0.28),
            CGPoint(x: 0.24, y: 0.40),
            CGPoint(x: 0.72, y: 0.36),
            CGPoint(x: 0.50, y: 0.52)
        ]

        var generated: [PixelFireworkParticle] = []
        for (idx, center) in centers.enumerated() {
            let delay = Double(idx) * 0.14
            let count = 28
            for i in 0..<count {
                let angle = (Double(i) / Double(count)) * Double.pi * 2.0 + Double.random(in: -0.14...0.14)
                let speed = Double.random(in: 95...245)
                generated.append(
                    PixelFireworkParticle(
                        originNorm: center,
                        velocity: CGVector(dx: cos(angle) * speed, dy: sin(angle) * speed - 65),
                        size: Bool.random() ? 6 : 4,
                        color: palette[(i + idx * 2) % palette.count],
                        delay: delay,
                        duration: Double.random(in: 1.0...1.45)
                    )
                )
            }
        }
        particles = generated
        burstStart = Date()

        // Multi-pop haptic firework feedback on iPhone!
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.42) {
            UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
        }
    }
}
