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
