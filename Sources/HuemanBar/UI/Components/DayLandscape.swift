import HuemanBarKit
import SwiftUI

/// A lakeside view of the selected phase. All paths are drawn at the actual window size.
struct DayLandscape: View {
    let phase: CircadianPhase
    var showPath = true

    var body: some View {
        Canvas { context, size in
            let paint = SkyPalette(phase: phase)
            let w = size.width
            let h = size.height
            guard w > 0, h > 0 else { return }
            let bounds = CGRect(origin: .zero, size: size)
            let shore = h * 0.74
            let center = CGPoint(x: w * 0.755, y: h * (phase == .night ? 0.46 : 0.31))
            let radius = h * (phase == .sleep ? 0.105 : 0.14)
            func noise(_ i: Int) -> CGFloat {
                CGFloat((i * 7919 &+ i * i * 37 &+ 719) % 10007) / 10007
            }
            func disk(_ p: CGPoint, _ r: CGFloat) -> Path {
                Path(ellipseIn: CGRect(x: p.x - r, y: p.y - r, width: r * 2, height: r * 2))
            }
            let sky = Gradient(stops: [
                .init(color: paint.zenith, location: 0),
                .init(color: paint.middle, location: 0.40),
                .init(color: paint.horizon, location: 0.71),
                .init(color: paint.water, location: 0.76),
                .init(color: paint.near, location: 1)
            ])
            context.fill(Path(bounds), with: .linearGradient(sky, startPoint: .zero, endPoint: CGPoint(x: 0, y: h)))
            if phase != .day {
                for i in 1...(phase == .sleep ? 78 : 26) {
                    let point = CGPoint(x: noise(i) * w, y: noise(101 + i) * h * 0.42)
                    context.fill(disk(point, noise(i + 40) * 0.9 + 0.3), with: .color(paint.sun.opacity(0.62)))
                }
            }
            context.fill(Path(bounds), with: .radialGradient(
                Gradient(colors: [paint.glow.opacity(0.94), paint.glow.opacity(0.23), .clear]),
                center: center, startRadius: radius, endRadius: h * 0.9))
            if showPath {
                var arc = Path()
                arc.move(to: CGPoint(x: w * 0.36, y: h * 0.59))
                arc.addQuadCurve(to: center, control: CGPoint(x: w * 0.56, y: -h * 0.14))
                arc.addQuadCurve(to: CGPoint(x: w * 1.04, y: h * 0.66),
                                 control: CGPoint(x: w * 0.90, y: h * (phase == .night ? 0.90 : 0.64)))
                context.stroke(arc, with: .color(paint.sun.opacity(0.57)), style: StrokeStyle(lineWidth: 1, dash: [3, 5]))
            }
            for i in 1...26 {
                let origin = CGPoint(x: noise(i + 50) * w, y: h * (0.32 + noise(4 * i) * 0.32))
                let length = h * (0.12 + 0.65 * noise(47 + i))
                var cloud = Path()
                cloud.move(to: origin)
                cloud.addQuadCurve(to: CGPoint(x: origin.x + length, y: origin.y),
                                   control: CGPoint(x: origin.x + length * 0.74, y: origin.y - noise(18 + i) * h * 0.042))
                context.fill(cloud, with: .color(paint.sun.opacity(0.15)))
            }
            for i in [1.8, 1.43, 1.18] {
                context.fill(disk(center, radius * i), with: .color(paint.sun.opacity(0.08)))
            }
            context.fill(disk(center, radius), with: .color(paint.sun))

            // Each pair is a position along the skyline, normalized to the view.
            func ridge(_ points: [(CGFloat, CGFloat)], color: Color, bottom: CGFloat, seed: Int) {
                var path = Path()
                path.move(to: CGPoint(x: points[0].0 * w, y: points[0].1 * h))
                for i in 1..<points.count {
                    let a = points[i - 1], b = points[i]
                    let count = max(1, Int((b.0 - a.0) * w / 3))
                    for j in 1...count {
                        let f = CGFloat(j) / CGFloat(count)
                        let y = a.1 + (b.1 - a.1) * f + noise(i * 103 + j + seed) * 0.013
                        path.addLine(to: CGPoint(x: (a.0 + (b.0 - a.0) * f) * w, y: y * h))
                    }
                }
                path.addLine(to: CGPoint(x: points.last!.0 * w, y: bottom))
                path.addLine(to: CGPoint(x: points[0].0 * w, y: bottom))
                path.closeSubpath()
                context.fill(path, with: .color(color))
            }
            ridge([(0,0.58), (0.37,0.42), (0.45,0.52), (0.52,0.36), (0.566,0.49), (0.59,0.46),
                   (0.65,0.57), (0.70,0.61), (0.74,0.59), (0.785,0.626), (0.84,0.51), (0.86,0.53),
                   (0.905,0.42), (0.93,0.45), (1,0.30)], color: paint.distant.opacity(0.70), bottom: shore, seed: 1)
            ridge([(0,0.56), (0.40,0.37), (0.48,0.53), (0.53,0.49), (0.61,0.64), (0.64,0.62),
                   (0.72,0.70), (0.775,0.694), (0.82,0.67), (0.9,0.58), (0.95,0.46), (1,0.50)],
                  color: paint.near.opacity(0.80), bottom: shore, seed: 36)
            for i in 0..<100 {
                let t = noise(i)
                let x = center.x + (noise(i + 115) - 0.5) * (0.4 + t * 1.7) * h
                let y = shore + t * (h - shore)
                let length = (noise(3 * i) * 0.12 + 0.02) * h
                var line = Path()
                line.move(to: CGPoint(x: x - length / 2, y: y))
                line.addLine(to: CGPoint(x: x + length / 2, y: y))
                let strength = max(0.04, 0.76 - abs(center.x - x) / h * 2.8 - t * 0.29)
                context.stroke(line, with: .color(paint.sun.opacity(strength)), lineWidth: 1)
            }
            ridge([(0,0.30), (0.36,0.49), (0.53,0.64), (0.60,0.75), (0.69,0.81), (0.59,0.83), (0.79,1)],
                  color: SkyPalette.ink, bottom: h, seed: 51)
            ridge([(0.80,1), (0.90,0.87), (0.835,0.85), (0.94,0.68), (1,0.60)],
                  color: SkyPalette.shore, bottom: h, seed: 42)
            var forest = Path()
            for i in 1...95 {
                let x = 0.856 + 0.154 * noise(i + 78)
                let base = (0.87 - (x - 0.856) * 1.64) * h
                let tall = (0.03 + (x - 0.85) * 1.9 * noise(12 + 2 * i)) * h
                for row in 0..<3 {
                    let half = tall * (0.063 + 0.025 * CGFloat(row))
                    let top = base - tall + CGFloat(row) * tall * 0.23
                    forest.move(to: CGPoint(x: x * w, y: top))
                    forest.addLine(to: CGPoint(x: x * w + half, y: top + tall * 0.58))
                    forest.addLine(to: CGPoint(x: x * w - half, y: top + tall * 0.58))
                    forest.closeSubpath()
                }
            }
            context.fill(forest, with: .color(SkyPalette.shore))
            let shade = Gradient(stops: [
                .init(color: SkyPalette.ink, location: 0),
                .init(color: SkyPalette.ink.opacity(0.87), location: 0.26),
                .init(color: SkyPalette.ink.opacity(0.42), location: 0.46),
                .init(color: .clear, location: 0.66)
            ])
            context.fill(Path(bounds), with: .linearGradient(shade, startPoint: .zero, endPoint: CGPoint(x: w, y: 0)))
        }
        .accessibilityHidden(true)
    }
}
