import SwiftUI
import UIKit

struct PlantCanvasView: View {
    let speciesID: PlantSpeciesID
    let plantDays: Double
    let airClarity: Double

    private var species: PlantSpecies {
        PlantCatalog.species(for: speciesID)
    }

    /// Normalized 0...1 real growth progress across the plant's real cycle.
    private var progress: Double {
        species.progress(forPlantDay: plantDays)
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            let sway = sin(t * 1.35) * (3.0 + progress * 5.0)

            Canvas { context, size in
                let w = size.width
                let h = size.height
                let soilY = h * 0.74
                let centerX = w * 0.5

                drawSky(context: &context, size: size, soilY: soilY, clarity: airClarity, time: t)
                drawSoilAndRoots(context: &context, size: size, soilY: soilY, centerX: centerX, progress: progress)

                switch speciesID {
                case .basil:
                    drawBasil(context: &context, centerX: centerX, soilY: soilY, maxH: h * 0.56, progress: progress, sway: sway)
                case .cherryTomato:
                    drawCherryTomato(context: &context, centerX: centerX, soilY: soilY, maxH: h * 0.58, progress: progress, sway: sway)
                case .sunflower:
                    drawSunflower(context: &context, centerX: centerX, soilY: soilY, maxH: h * 0.60, progress: progress, sway: sway)
                }
            }
        }
    }

    // MARK: - Sky & Air Clarity Backdrop

    private func drawSky(context: inout GraphicsContext, size: CGSize, soilY: CGFloat, clarity: Double, time: TimeInterval) {
        let topHazy = Color(red: 0.62, green: 0.65, blue: 0.67)
        let topClear = Color(red: 0.54, green: 0.80, blue: 0.94)
        let bottomHazy = Color(red: 0.79, green: 0.80, blue: 0.78)
        let bottomClear = Color(red: 0.90, green: 0.96, blue: 0.92)

        let topColor = blendColor(from: topHazy, to: topClear, factor: clarity)
        let bottomColor = blendColor(from: bottomHazy, to: bottomClear, factor: clarity)

        let skyRect = CGRect(x: 0, y: 0, width: size.width, height: soilY + 12)
        context.fill(
            Path(skyRect),
            with: .linearGradient(
                Gradient(colors: [topColor, bottomColor]),
                startPoint: CGPoint(x: size.width * 0.5, y: 0),
                endPoint: CGPoint(x: size.width * 0.5, y: soilY)
            )
        )

        // Warm sun glow strengthens as air clears
        let sunCenter = CGPoint(x: size.width * 0.80, y: size.height * 0.18)
        let sunRadius = 26.0 + clarity * 22.0 + sin(time * 0.8) * 2.0
        let sunGlow = CGRect(
            x: sunCenter.x - sunRadius * 2.2,
            y: sunCenter.y - sunRadius * 2.2,
            width: sunRadius * 4.4,
            height: sunRadius * 4.4
        )
        context.fill(
            Path(ellipseIn: sunGlow),
            with: .radialGradient(
                Gradient(colors: [
                    Color(red: 1.0, green: 0.95, blue: 0.72).opacity(0.35 + clarity * 0.45),
                    Color(red: 1.0, green: 0.92, blue: 0.65).opacity(0.0)
                ]),
                center: sunCenter,
                startRadius: 2,
                endRadius: sunRadius * 2.2
            )
        )

        let sunCore = CGRect(
            x: sunCenter.x - 16,
            y: sunCenter.y - 16,
            width: 32,
            height: 32
        )
        context.fill(
            Path(ellipseIn: sunCore),
            with: .color(Color(red: 1.0, green: 0.96, blue: 0.78).opacity(0.50 + clarity * 0.45))
        )

        // Soft clearing haze wisps early on (Days 0-6)
        let hazeAlpha = max(0, (1.0 - clarity) * 0.34)
        if hazeAlpha > 0.01 {
            let drift = CGFloat((time * 8.0).truncatingRemainder(dividingBy: Double(size.width + 120))) - 60
            for i in 0..<3 {
                let y = size.height * (0.22 + CGFloat(i) * 0.15)
                let x = (drift + CGFloat(i) * 110).truncatingRemainder(dividingBy: size.width + 100) - 50
                let wisp = CGRect(x: x, y: y, width: 130, height: 26)
                context.fill(Path(ellipseIn: wisp), with: .color(Color.white.opacity(hazeAlpha)))
            }
        }
    }

    // MARK: - Soil & Underground Roots

    private func drawSoilAndRoots(context: inout GraphicsContext, size: CGSize, soilY: CGFloat, centerX: CGFloat, progress: Double) {
        // Gentle mounded horizon
        var soilPath = Path()
        soilPath.move(to: CGPoint(x: 0, y: soilY + 8))
        soilPath.addQuadCurve(
            to: CGPoint(x: size.width, y: soilY + 8),
            control: CGPoint(x: centerX, y: soilY - 14)
        )
        soilPath.addLine(to: CGPoint(x: size.width, y: size.height))
        soilPath.addLine(to: CGPoint(x: 0, y: size.height))
        soilPath.closeSubpath()

        context.fill(
            soilPath,
            with: .linearGradient(
                Gradient(colors: [
                    Color(red: 0.35, green: 0.24, blue: 0.17),
                    Color(red: 0.21, green: 0.14, blue: 0.10)
                ]),
                startPoint: CGPoint(x: centerX, y: soilY - 8),
                endPoint: CGPoint(x: centerX, y: size.height)
            )
        )

        // Subtle topsoil highlight ribbon
        var rim = Path()
        rim.move(to: CGPoint(x: 0, y: soilY + 8))
        rim.addQuadCurve(
            to: CGPoint(x: size.width, y: soilY + 8),
            control: CGPoint(x: centerX, y: soilY - 14)
        )
        context.stroke(rim, with: .color(Color(red: 0.48, green: 0.35, blue: 0.24).opacity(0.6)), lineWidth: 2)

        // Underground seed & growing roots (even Day 0 shows alive subterranean progress!)
        let rootDepth = min(size.height - soilY - 12, CGFloat(10.0 + progress * 46.0))
        let seedY = soilY + 12

        var mainRoot = Path()
        mainRoot.move(to: CGPoint(x: centerX, y: seedY))
        mainRoot.addQuadCurve(
            to: CGPoint(x: centerX + 2, y: seedY + rootDepth),
            control: CGPoint(x: centerX - 6, y: seedY + rootDepth * 0.55)
        )
        context.stroke(
            mainRoot,
            with: .color(Color(red: 0.78, green: 0.67, blue: 0.52).opacity(0.65)),
            style: StrokeStyle(lineWidth: 2.2, lineCap: .round)
        )

        // Lateral rootlets grow over time
        let branchCount = Int(2 + progress * 5)
        for i in 0..<branchCount {
            let frac = CGFloat(i + 1) / CGFloat(branchCount + 1)
            let startY = seedY + rootDepth * frac
            let side: CGFloat = (i % 2 == 0) ? -1 : 1
            let spread = CGFloat(10 + progress * 34) * (1.0 - frac * 0.35)
            var branch = Path()
            branch.move(to: CGPoint(x: centerX, y: startY))
            branch.addQuadCurve(
                to: CGPoint(x: centerX + side * spread, y: startY + 12),
                control: CGPoint(x: centerX + side * spread * 0.55, y: startY + 3)
            )
            context.stroke(
                branch,
                with: .color(Color(red: 0.76, green: 0.64, blue: 0.49).opacity(0.45)),
                style: StrokeStyle(lineWidth: 1.4, lineCap: .round)
            )
        }

        // Seed shell visible underground during germination
        if progress < 0.25 {
            let seedRect = CGRect(x: centerX - 7, y: seedY - 5, width: 14, height: 10)
            context.fill(Path(ellipseIn: seedRect), with: .color(Color(red: 0.84, green: 0.75, blue: 0.56)))
            context.stroke(Path(ellipseIn: seedRect), with: .color(Color(red: 0.42, green: 0.31, blue: 0.19)), lineWidth: 1.2)
        }
    }

    // MARK: - Sweet Basil (30-Day Real Cycle)

    private func drawBasil(context: inout GraphicsContext, centerX: CGFloat, soilY: CGFloat, maxH: CGFloat, progress: Double, sway: Double) {
        let emergence = normalized(progress, from: 0.12, to: 1.0)
        guard emergence > 0.01 else {
            drawTinySoilCrack(context: &context, centerX: centerX, soilY: soilY, progress: progress)
            return
        }

        let stemH = maxH * CGFloat(0.16 + emergence * 0.76)
        let tip = CGPoint(x: centerX + CGFloat(sway * 0.8), y: soilY - stemH)
        let ctrl = CGPoint(x: centerX + CGFloat(sway * 0.3), y: soilY - stemH * 0.5)

        var stem = Path()
        stem.move(to: CGPoint(x: centerX, y: soilY))
        stem.addQuadCurve(to: tip, control: ctrl)
        context.stroke(
            stem,
            with: .color(Color(red: 0.22, green: 0.54, blue: 0.28)),
            style: StrokeStyle(lineWidth: CGFloat(3.0 + emergence * 4.0), lineCap: .round)
        )

        // Paired cupped basil leaves along tiers
        let tiers = 5
        for tier in 0..<tiers {
            let tierStart = 0.14 + Double(tier) * 0.16
            let leafGrowth = normalized(progress, from: tierStart, to: tierStart + 0.22)
            guard leafGrowth > 0.02 else { continue }

            let frac = CGFloat(0.28 + Double(tier) * 0.17)
            let anchor = quadPoint(
                p0: CGPoint(x: centerX, y: soilY),
                p1: ctrl,
                p2: tip,
                t: min(0.98, frac)
            )
            let sizeScale = CGFloat(leafGrowth) * (1.0 - CGFloat(tier) * 0.08)
            let leafLen = (34.0 + CGFloat(emergence) * 14.0) * sizeScale
            let leafW = 20.0 * sizeScale

            drawLeaf(
                context: &context,
                origin: anchor,
                angle: -Double.pi * 0.74 - Double(tier) * 0.05 + sway * 0.01,
                length: leafLen,
                width: leafW,
                fill: Color(red: 0.20, green: 0.62, blue: 0.33),
                highlight: Color(red: 0.42, green: 0.78, blue: 0.44)
            )
            drawLeaf(
                context: &context,
                origin: anchor,
                angle: -Double.pi * 0.26 + Double(tier) * 0.05 + sway * 0.01,
                length: leafLen,
                width: leafW,
                fill: Color(red: 0.17, green: 0.56, blue: 0.29),
                highlight: Color(red: 0.38, green: 0.75, blue: 0.42)
            )
        }

        // Crown pair of fresh tender leaves at the tip
        let crownScale = CGFloat(normalized(progress, from: 0.20, to: 0.65))
        if crownScale > 0.05 {
            drawLeaf(
                context: &context,
                origin: tip,
                angle: -Double.pi * 0.58 + sway * 0.015,
                length: 28 * crownScale,
                width: 15 * crownScale,
                fill: Color(red: 0.30, green: 0.72, blue: 0.38),
                highlight: Color(red: 0.54, green: 0.86, blue: 0.52)
            )
            drawLeaf(
                context: &context,
                origin: tip,
                angle: -Double.pi * 0.42 + sway * 0.015,
                length: 28 * crownScale,
                width: 15 * crownScale,
                fill: Color(red: 0.26, green: 0.68, blue: 0.35),
                highlight: Color(red: 0.50, green: 0.83, blue: 0.48)
            )
        }
    }

    // MARK: - Cherry Tomato (60-Day Real Cycle)

    private func drawCherryTomato(context: inout GraphicsContext, centerX: CGFloat, soilY: CGFloat, maxH: CGFloat, progress: Double, sway: Double) {
        let emergence = normalized(progress, from: 0.10, to: 1.0)
        guard emergence > 0.01 else {
            drawTinySoilCrack(context: &context, centerX: centerX, soilY: soilY, progress: progress)
            return
        }

        // Wooden garden stake appears once vine starts climbing
        if progress > 0.28 {
            let stakeAlpha = normalized(progress, from: 0.28, to: 0.40)
            var stake = Path()
            stake.move(to: CGPoint(x: centerX - 18, y: soilY + 2))
            stake.addLine(to: CGPoint(x: centerX - 18, y: soilY - maxH * 0.94))
            context.stroke(
                stake,
                with: .color(Color(red: 0.58, green: 0.43, blue: 0.28).opacity(stakeAlpha * 0.75)),
                style: StrokeStyle(lineWidth: 4.5, lineCap: .round)
            )
        }

        let vineH = maxH * CGFloat(0.14 + emergence * 0.82)
        let tip = CGPoint(x: centerX + CGFloat(sway * 0.9), y: soilY - vineH)
        let ctrl = CGPoint(x: centerX - 10 + CGFloat(sway * 0.35), y: soilY - vineH * 0.52)

        var stem = Path()
        stem.move(to: CGPoint(x: centerX, y: soilY))
        stem.addQuadCurve(to: tip, control: ctrl)
        context.stroke(
            stem,
            with: .color(Color(red: 0.22, green: 0.52, blue: 0.24)),
            style: StrokeStyle(lineWidth: CGFloat(3.0 + emergence * 3.8), lineCap: .round)
        )

        // Side branches with feathery leaves
        let branches: [(frac: CGFloat, side: CGFloat, start: Double)] = [
            (0.32, 1, 0.15),
            (0.46, -1, 0.24),
            (0.60, 1, 0.34),
            (0.74, -1, 0.44),
            (0.86, 1, 0.52)
        ]

        let blossomFactor = normalized(progress, from: 0.52, to: 0.72)
        let fruitGrowth = normalized(progress, from: 0.72, to: 0.92)
        let ripenFactor = normalized(progress, from: 0.85, to: 0.98)

        for (index, b) in branches.enumerated() {
            let g = normalized(progress, from: b.start, to: b.start + 0.20)
            guard g > 0.02 else { continue }

            let origin = quadPoint(p0: CGPoint(x: centerX, y: soilY), p1: ctrl, p2: tip, t: b.frac)
            let bLen = CGFloat(28 + g * 30)
            let endPt = CGPoint(
                x: origin.x + b.side * bLen + CGFloat(sway * 0.4),
                y: origin.y - CGFloat(10 + g * 10)
            )

            var branchPath = Path()
            branchPath.move(to: origin)
            branchPath.addQuadCurve(
                to: endPt,
                control: CGPoint(x: (origin.x + endPt.x) * 0.5, y: origin.y - 12)
            )
            context.stroke(
                branchPath,
                with: .color(Color(red: 0.24, green: 0.56, blue: 0.26)),
                style: StrokeStyle(lineWidth: 2.4, lineCap: .round)
            )

            // Compound tomato leaflets
            let baseAngle = b.side > 0 ? -0.35 : -Double.pi + 0.35
            drawLeaf(
                context: &context,
                origin: endPt,
                angle: baseAngle,
                length: CGFloat(22 * g),
                width: CGFloat(10 * g),
                fill: Color(red: 0.21, green: 0.59, blue: 0.28),
                highlight: Color(red: 0.40, green: 0.74, blue: 0.40)
            )
            let midPt = CGPoint(x: (origin.x + endPt.x) * 0.55, y: (origin.y + endPt.y) * 0.55)
            drawLeaf(
                context: &context,
                origin: midPt,
                angle: baseAngle - Double(b.side) * 0.55,
                length: CGFloat(18 * g),
                width: CGFloat(9 * g),
                fill: Color(red: 0.18, green: 0.53, blue: 0.25),
                highlight: Color(red: 0.36, green: 0.70, blue: 0.37)
            )

            // Yellow blossoms (Days 32-45) -> green fruit (Days 45-55) -> ruby cherry tomatoes (Days 55-60)
            if index >= 1 {
                let clusterCenter = CGPoint(x: midPt.x + b.side * 8, y: midPt.y + 10)
                if fruitGrowth > 0.05 {
                    let fruitColor = blendColor(
                        from: Color(red: 0.48, green: 0.74, blue: 0.28),
                        to: Color(red: 0.88, green: 0.19, blue: 0.18),
                        factor: ripenFactor
                    )
                    let radius = CGFloat(4.5 + fruitGrowth * 5.0)
                    let offsets: [CGPoint] = [
                        CGPoint(x: -5, y: 2),
                        CGPoint(x: 6, y: 6),
                        CGPoint(x: -1, y: 12)
                    ]
                    for off in offsets {
                        let c = CGPoint(x: clusterCenter.x + off.x, y: clusterCenter.y + off.y)
                        let rect = CGRect(x: c.x - radius, y: c.y - radius, width: radius * 2, height: radius * 2)
                        context.fill(Path(ellipseIn: rect), with: .color(fruitColor))
                        // Glossy highlight dot
                        let shine = CGRect(x: c.x - radius * 0.45, y: c.y - radius * 0.45, width: radius * 0.45, height: radius * 0.45)
                        context.fill(Path(ellipseIn: shine), with: .color(Color.white.opacity(0.45)))
                    }
                } else if blossomFactor > 0.05 {
                    let starR = CGFloat(4.0 + blossomFactor * 4.0)
                    drawTinyYellowBlossom(context: &context, center: clusterCenter, radius: starR)
                }
            }
        }
    }

    // MARK: - Mammoth Sunflower (90-Day Real Cycle)

    private func drawSunflower(context: inout GraphicsContext, centerX: CGFloat, soilY: CGFloat, maxH: CGFloat, progress: Double, sway: Double) {
        let emergence = normalized(progress, from: 0.07, to: 1.0)
        guard emergence > 0.01 else {
            drawTinySoilCrack(context: &context, centerX: centerX, soilY: soilY, progress: progress)
            return
        }

        let stalkH = maxH * CGFloat(0.12 + emergence * 0.82)
        let headCenter = CGPoint(x: centerX + CGFloat(sway), y: soilY - stalkH)
        let ctrl = CGPoint(x: centerX + CGFloat(sway * 0.35), y: soilY - stalkH * 0.5)

        // Thick sunflower stalk
        var stalk = Path()
        stalk.move(to: CGPoint(x: centerX, y: soilY))
        stalk.addQuadCurve(to: headCenter, control: ctrl)
        context.stroke(
            stalk,
            with: .color(Color(red: 0.24, green: 0.54, blue: 0.25)),
            style: StrokeStyle(lineWidth: CGFloat(3.5 + emergence * 6.5), lineCap: .round)
        )

        // Broad heart-shaped leaves along the stalk
        let leafSpecs: [(frac: CGFloat, side: CGFloat, start: Double, size: CGFloat)] = [
            (0.28, -1, 0.10, 36),
            (0.36, 1, 0.14, 38),
            (0.52, -1, 0.26, 44),
            (0.62, 1, 0.34, 42),
            (0.76, -1, 0.44, 36),
            (0.82, 1, 0.50, 34)
        ]

        for spec in leafSpecs {
            let g = normalized(progress, from: spec.start, to: spec.start + 0.18)
            guard g > 0.02 else { continue }
            let origin = quadPoint(p0: CGPoint(x: centerX, y: soilY), p1: ctrl, p2: headCenter, t: spec.frac)
            let angle = spec.side < 0 ? (-Double.pi * 0.72 + sway * 0.012) : (-Double.pi * 0.28 + sway * 0.012)
            drawLeaf(
                context: &context,
                origin: origin,
                angle: angle,
                length: spec.size * CGFloat(g),
                width: spec.size * 0.56 * CGFloat(g),
                fill: Color(red: 0.21, green: 0.58, blue: 0.27),
                highlight: Color(red: 0.42, green: 0.76, blue: 0.39)
            )
        }

        // Star Bud (Days 45-65) -> Golden Petals (Days 65-90)
        let budScale = normalized(progress, from: 0.46, to: 0.68)
        let bloomScale = normalized(progress, from: 0.68, to: 0.96)

        if bloomScale > 0.02 {
            let petalCount = 18
            let innerR = CGFloat(14.0 + bloomScale * 8.0)
            let petalLen = CGFloat(14.0 + bloomScale * 24.0)
            let petalW = CGFloat(7.0 + bloomScale * 4.5)

            // Back golden-orange petals
            for i in 0..<petalCount {
                let angle = (Double(i) / Double(petalCount)) * Double.pi * 2.0 + 0.17 + sway * 0.008
                drawSunflowerPetal(
                    context: &context,
                    center: headCenter,
                    angle: angle,
                    innerR: innerR * 0.85,
                    length: petalLen * 0.95,
                    width: petalW,
                    color: Color(red: 0.96, green: 0.67, blue: 0.10)
                )
            }
            // Front bright yellow petals
            for i in 0..<petalCount {
                let angle = (Double(i) / Double(petalCount)) * Double.pi * 2.0 + sway * 0.008
                drawSunflowerPetal(
                    context: &context,
                    center: headCenter,
                    angle: angle,
                    innerR: innerR * 0.8,
                    length: petalLen,
                    width: petalW * 0.9,
                    color: Color(red: 1.0, green: 0.83, blue: 0.16)
                )
            }

            // Warm Fibonacci seed disc
            let discRect = CGRect(
                x: headCenter.x - innerR,
                y: headCenter.y - innerR,
                width: innerR * 2,
                height: innerR * 2
            )
            context.fill(
                Path(ellipseIn: discRect),
                with: .radialGradient(
                    Gradient(colors: [
                        Color(red: 0.39, green: 0.24, blue: 0.12),
                        Color(red: 0.24, green: 0.14, blue: 0.07)
                    ]),
                    center: headCenter,
                    startRadius: 2,
                    endRadius: innerR
                )
            )

            // Golden angle Fibonacci seed dots
            let dotCount = Int(20 + bloomScale * 36)
            let goldenAngle = 2.399963229728653
            for n in 0..<dotCount {
                let r = sqrt(Double(n) / Double(max(1, dotCount))) * Double(innerR - 3)
                let theta = Double(n) * goldenAngle
                let pt = CGPoint(
                    x: headCenter.x + CGFloat(cos(theta) * r),
                    y: headCenter.y + CGFloat(sin(theta) * r)
                )
                let dot = CGRect(x: pt.x - 1.3, y: pt.y - 1.3, width: 2.6, height: 2.6)
                context.fill(Path(ellipseIn: dot), with: .color(Color(red: 0.62, green: 0.44, blue: 0.22).opacity(0.75)))
            }
        } else if budScale > 0.02 {
            // Tight green star bud crown
            let r = CGFloat(6.0 + budScale * 11.0)
            let sepalCount = 8
            for i in 0..<sepalCount {
                let angle = (Double(i) / Double(sepalCount)) * Double.pi * 2.0
                drawSunflowerPetal(
                    context: &context,
                    center: headCenter,
                    angle: angle,
                    innerR: r * 0.4,
                    length: r * 1.1,
                    width: r * 0.55,
                    color: Color(red: 0.22, green: 0.58, blue: 0.26)
                )
            }
            let budRect = CGRect(x: headCenter.x - r, y: headCenter.y - r, width: r * 2, height: r * 2)
            context.fill(Path(ellipseIn: budRect), with: .color(Color(red: 0.34, green: 0.66, blue: 0.30)))
        } else {
            // Early seedling cotyledons at tip
            let cotScale = CGFloat(normalized(progress, from: 0.07, to: 0.20))
            drawLeaf(
                context: &context,
                origin: headCenter,
                angle: -Double.pi * 0.78,
                length: 18 * cotScale,
                width: 10 * cotScale,
                fill: Color(red: 0.35, green: 0.72, blue: 0.36),
                highlight: Color(red: 0.55, green: 0.85, blue: 0.50)
            )
            drawLeaf(
                context: &context,
                origin: headCenter,
                angle: -Double.pi * 0.22,
                length: 18 * cotScale,
                width: 10 * cotScale,
                fill: Color(red: 0.30, green: 0.68, blue: 0.33),
                highlight: Color(red: 0.50, green: 0.82, blue: 0.46)
            )
        }
    }

    // MARK: - Drawing Primitives

    private func drawTinySoilCrack(context: inout GraphicsContext, centerX: CGFloat, soilY: CGFloat, progress: Double) {
        let lift = CGFloat(min(1.0, progress / 0.12) * 8.0)
        var sprout = Path()
        sprout.move(to: CGPoint(x: centerX, y: soilY))
        sprout.addQuadCurve(
            to: CGPoint(x: centerX + 4, y: soilY - lift),
            control: CGPoint(x: centerX - 4, y: soilY - lift * 0.7)
        )
        context.stroke(
            sprout,
            with: .color(Color(red: 0.46, green: 0.76, blue: 0.38)),
            style: StrokeStyle(lineWidth: 2.5, lineCap: .round)
        )
    }

    private func drawLeaf(
        context: inout GraphicsContext,
        origin: CGPoint,
        angle: Double,
        length: CGFloat,
        width: CGFloat,
        fill: Color,
        highlight: Color
    ) {
        guard length > 1, width > 1 else { return }
        let cosA = CGFloat(cos(angle))
        let sinA = CGFloat(sin(angle))
        let perpX = -sinA
        let perpY = cosA

        let tip = CGPoint(x: origin.x + cosA * length, y: origin.y + sinA * length)
        let mid = CGPoint(x: origin.x + cosA * (length * 0.48), y: origin.y + sinA * (length * 0.48))
        let leftCtrl = CGPoint(x: mid.x + perpX * width, y: mid.y + perpY * width)
        let rightCtrl = CGPoint(x: mid.x - perpX * width, y: mid.y - perpY * width)

        var path = Path()
        path.move(to: origin)
        path.addQuadCurve(to: tip, control: leftCtrl)
        path.addQuadCurve(to: origin, control: rightCtrl)
        path.closeSubpath()

        context.fill(
            path,
            with: .linearGradient(
                Gradient(colors: [fill, highlight]),
                startPoint: origin,
                endPoint: tip
            )
        )

        var vein = Path()
        vein.move(to: origin)
        vein.addLine(to: CGPoint(x: origin.x + cosA * length * 0.78, y: origin.y + sinA * length * 0.78))
        context.stroke(vein, with: .color(Color.white.opacity(0.28)), lineWidth: 1.0)
    }

    private func drawSunflowerPetal(
        context: inout GraphicsContext,
        center: CGPoint,
        angle: Double,
        innerR: CGFloat,
        length: CGFloat,
        width: CGFloat,
        color: Color
    ) {
        let cosA = CGFloat(cos(angle))
        let sinA = CGFloat(sin(angle))
        let start = CGPoint(x: center.x + cosA * innerR, y: center.y + sinA * innerR)
        let tip = CGPoint(x: center.x + cosA * (innerR + length), y: center.y + sinA * (innerR + length))
        let mid = CGPoint(x: center.x + cosA * (innerR + length * 0.45), y: center.y + sinA * (innerR + length * 0.45))
        let perpX = -sinA
        let perpY = cosA

        var path = Path()
        path.move(to: start)
        path.addQuadCurve(to: tip, control: CGPoint(x: mid.x + perpX * width, y: mid.y + perpY * width))
        path.addQuadCurve(to: start, control: CGPoint(x: mid.x - perpX * width, y: mid.y - perpY * width))
        path.closeSubpath()

        context.fill(path, with: .color(color))
    }

    private func drawTinyYellowBlossom(context: inout GraphicsContext, center: CGPoint, radius: CGFloat) {
        for i in 0..<5 {
            let angle = (Double(i) / 5.0) * Double.pi * 2.0
            let tip = CGPoint(
                x: center.x + CGFloat(cos(angle)) * radius,
                y: center.y + CGFloat(sin(angle)) * radius
            )
            var petal = Path()
            petal.move(to: center)
            petal.addLine(to: tip)
            context.stroke(
                petal,
                with: .color(Color(red: 1.0, green: 0.86, blue: 0.20)),
                style: StrokeStyle(lineWidth: 2.6, lineCap: .round)
            )
        }
    }

    // MARK: - Math Helpers

    private func normalized(_ value: Double, from start: Double, to end: Double) -> Double {
        guard end > start else { return 0 }
        return min(1.0, max(0.0, (value - start) / (end - start)))
    }

    private func quadPoint(p0: CGPoint, p1: CGPoint, p2: CGPoint, t: CGFloat) -> CGPoint {
        let mt = 1 - t
        let x = mt * mt * p0.x + 2 * mt * t * p1.x + t * t * p2.x
        let y = mt * mt * p0.y + 2 * mt * t * p1.y + t * t * p2.y
        return CGPoint(x: x, y: y)
    }

    private func blendColor(from: Color, to: Color, factor: Double) -> Color {
        let f = min(1.0, max(0.0, factor))
        let uiFrom = UIColor(from)
        let uiTo = UIColor(to)
        var r1: CGFloat = 0, g1: CGFloat = 0, b1: CGFloat = 0, a1: CGFloat = 0
        var r2: CGFloat = 0, g2: CGFloat = 0, b2: CGFloat = 0, a2: CGFloat = 0
        uiFrom.getRed(&r1, green: &g1, blue: &b1, alpha: &a1)
        uiTo.getRed(&r2, green: &g2, blue: &b2, alpha: &a2)
        return Color(
            red: Double(r1 + (r2 - r1) * CGFloat(f)),
            green: Double(g1 + (g2 - g1) * CGFloat(f)),
            blue: Double(b1 + (b2 - b1) * CGFloat(f)),
            opacity: Double(a1 + (a2 - a1) * CGFloat(f))
        )
    }
}
