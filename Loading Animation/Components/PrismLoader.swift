//
//  PrismLoader.swift
//  Loading Animation
//
//  Style: Prism — three layered particle rings that counter-rotate and
//  continuously shift hue, referencing how a prism disperses white light
//  into a chromatic spectrum.
//
//  Animation technique:
//  ┌─────────────────────────────────────────────────────────────────────────┐
//  │  A master rotation angle drives the whole assembly.  Each ring applies  │
//  │  a small counter-rotation at its own rate, producing chromatic shear.   │
//  │                                                                         │
//  │  Particle hue = layerHueOffset + globalHueShift + (i / particleCount), │
//  │  creating a rainbow that advances in time and wraps around the circle.  │
//  │                                                                         │
//  │  The center "diamond" shape is a rotated square path; it scales with   │
//  │  a sin pulse and its hue follows the global shift — visually anchoring  │
//  │  the dispersal origin point.                                             │
//  └─────────────────────────────────────────────────────────────────────────┘
//

import SwiftUI

// MARK: - PrismLoader

struct PrismLoader: View {

    let config: LoaderConfiguration
    let isAnimating: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private struct Layer {
        let count: Int
        let radiusFactor: CGFloat
        let counterSpeed: Double   // additional angular offset vs master
        let dotRadius: CGFloat
        let hueOffset: Double      // base hue shift for this layer (0–1)
    }

    private let layers: [Layer] = [
        Layer(count: 6,  radiusFactor: 0.20, counterSpeed: -0.28, dotRadius: 9.5,  hueOffset: 0.00),
        Layer(count: 9,  radiusFactor: 0.34, counterSpeed:  0.14, dotRadius: 7.5,  hueOffset: 0.11),
        Layer(count: 12, radiusFactor: 0.47, counterSpeed: -0.09, dotRadius: 6.0,  hueOffset: 0.24),
    ]

    // MARK: Body

    var body: some View {
        TimelineView(.animation(paused: !isAnimating || reduceMotion)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate * config.speed
            Canvas(opaque: false, colorMode: .linear, rendersAsynchronously: false) { ctx, size in
                drawPrism(&ctx, size: size, t: t)
            }
        }
        .frame(width: config.size, height: config.size)
        .accessibilityLabel(LoaderStyle.prism.accessibilityDescription)
        .accessibilityAddTraits(.isImage)
    }

    // MARK: - Canvas drawing

    private func drawPrism(_ ctx: inout GraphicsContext, size: CGSize, t: Double) {
        let cx       = size.width  / 2
        let cy       = size.height / 2
        let halfSize = min(size.width, size.height) / 2

        let masterAngle = t * 0.62
        // Global hue cycles through a full rainbow every ~5 s at speed 1.
        let hueShift = (t / 5.0).truncatingRemainder(dividingBy: 1.0)

        // Draw largest layer first (painter's algorithm gives correct overlap)
        for layer in layers.reversed() {
            let orbitR = halfSize * layer.radiusFactor
            for i in 0 ..< layer.count {
                let baseAngle = .pi * 2.0 * Double(i) / Double(layer.count)
                let angle     = baseAngle + masterAngle + layer.counterSpeed * t

                let px = cx + orbitR * cos(angle)
                let py = cy + orbitR * sin(angle)

                // Hue per particle: layer offset + global shift + angular index
                let hue   = (layer.hueOffset + hueShift + Double(i) / Double(layer.count))
                              .truncatingRemainder(dividingBy: 1.0)
                let color = Color(hue: hue, saturation: 0.88, brightness: 1.0)

                // Depth-based scale and opacity (same technique as AuroraLoader)
                let depth   = (sin(angle) + 1.0) / 2.0
                let scale   = 0.52 + 0.48 * depth
                let opacity = 0.38 + 0.62 * depth

                drawPrismParticle(&ctx,
                                  x: px, y: py,
                                  radius: layer.dotRadius * scale,
                                  color: color,
                                  opacity: opacity)
            }
        }

        // ── Central diamond ──────────────────────────────────────────────────
        let coreR      = halfSize * 0.10
        let coreScale  = 1.0 + 0.08 * sin(t * 2.2)
        let coreColor  = Color(hue: hueShift, saturation: 0.72, brightness: 1.0)
        drawDiamond(&ctx, cx: cx, cy: cy,
                    size: coreR * coreScale,
                    angle: t * 1.4,
                    color: coreColor)
    }

    // ── Helpers ──────────────────────────────────────────────────────────────

    private func drawPrismParticle(_ ctx: inout GraphicsContext,
                                   x: Double, y: Double,
                                   radius: Double,
                                   color: Color,
                                   opacity: Double) {
        ctx.drawLayer { glow in
            glow.addFilter(.blur(radius: radius * 1.5))
            glow.opacity = opacity * 0.52
            glow.fill(ellipseRect(x, y, radius * 2.2), with: .color(color))
        }
        ctx.opacity = opacity
        ctx.fill(ellipseRect(x, y, radius), with: .color(color))
        ctx.opacity = 1.0
    }

    /// Diamond = a square path rotated by `angle` radians.
    private func drawDiamond(_ ctx: inout GraphicsContext,
                             cx: Double, cy: Double,
                             size: Double, angle: Double,
                             color: Color) {
        // Glow halo under the diamond
        ctx.drawLayer { g in
            g.addFilter(.blur(radius: size * 2.2))
            g.opacity = 0.58
            g.fill(ellipseRect(cx, cy, size * 2.0), with: .color(color))
        }

        // Diamond vertices (square rotated by `angle`)
        let vertices: [(CGFloat, CGFloat)] = [
            (0, -size), (size * 0.72, 0), (0, size), (-size * 0.72, 0)
        ]
        let cosA = cos(angle), sinA = sin(angle)
        var path = Path()
        for (idx, (dx, dy)) in vertices.enumerated() {
            let pt = CGPoint(
                x: cx + dx * cosA - dy * sinA,
                y: cy + dx * sinA + dy * cosA
            )
            if idx == 0 { path.move(to: pt) } else { path.addLine(to: pt) }
        }
        path.closeSubpath()

        ctx.fill(path, with: .color(color.opacity(0.88)))
        ctx.stroke(path, with: .color(.white.opacity(0.75)), lineWidth: 1.5)
    }

    @inline(__always)
    private func ellipseRect(_ cx: Double, _ cy: Double, _ r: Double) -> Path {
        Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2))
    }
}

// MARK: - Preview

#Preview("Prism — Dark") {
    ZStack {
        Color.loaderInk.ignoresSafeArea()
        PrismLoader(
            config: LoaderConfiguration(
                size:      260,
                colors:    [.loaderAmber, .loaderRose, .loaderViolet, .loaderCyan, .loaderMint],
                speed:     1.0,
                lineWidth: 2.5,
                style:     .prism
            ),
            isAnimating: true
        )
    }
}
