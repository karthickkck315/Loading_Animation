//
//  EclipseLoader.swift
//  Loading Animation
//
//  Style: Eclipse — three orbital rings tilted at 60 ° intervals, each carrying
//  a luminous "moon" that leaves a comet-like trail.
//
//  Animation technique:
//  ┌─────────────────────────────────────────────────────────────────────────┐
//  │  Each ring is a flat ellipse (semi-minor axis ≈ 38 % of semi-major)    │
//  │  rotated in-plane at a unique tilt angle, creating the visual illusion  │
//  │  of 3-D orbital planes projected onto 2-D.                              │
//  │                                                                         │
//  │  The moon traverses its ring via the parametric ellipse equation.       │
//  │  The comet tail is drawn by rendering N ghost copies at angles behind   │
//  │  the moon head, each geometrically smaller and lower in opacity.        │
//  │                                                                         │
//  │  GraphicsContext.drawLayer with .blur filter provides the glow; each    │
//  │  layer is isolated so blur does not bleed into adjacent elements.       │
//  └─────────────────────────────────────────────────────────────────────────┘
//

import SwiftUI

// MARK: - EclipseLoader

struct EclipseLoader: View {

    let config: LoaderConfiguration
    let isAnimating: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private struct Ring {
        let tiltDegrees: Double   // rotation of ellipse in XY plane
        let angularSpeed: Double  // rad/s for moon orbit
        let colorIndex: Int
    }

    private let rings: [Ring] = [
        Ring(tiltDegrees:  0,  angularSpeed:  1.00, colorIndex: 0),
        Ring(tiltDegrees: 60,  angularSpeed: -0.72, colorIndex: 1),
        Ring(tiltDegrees: 120, angularSpeed:  0.88, colorIndex: 2),
    ]

    /// How many ghost steps behind the moon head form the comet tail.
    private let tailSteps = 14

    // MARK: Body

    var body: some View {
        TimelineView(.animation(paused: !isAnimating || reduceMotion)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate * config.speed
            Canvas(opaque: false, colorMode: .linear, rendersAsynchronously: false) { ctx, size in
                drawEclipse(&ctx, size: size, t: t)
            }
        }
        .frame(width: config.size, height: config.size)
        .accessibilityLabel(LoaderStyle.eclipse.accessibilityDescription)
        .accessibilityAddTraits(.isImage)
    }

    // MARK: - Canvas drawing

    private func drawEclipse(_ ctx: inout GraphicsContext, size: CGSize, t: Double) {
        let cx       = size.width  / 2
        let cy       = size.height / 2
        let halfSize = min(size.width, size.height) / 2

        // Ellipse geometry: semi-major a, semi-minor b (perspective foreshortening)
        let a = halfSize * 0.45
        let b = a * 0.38

        // ── 1. Ring tracks (dim stroked ellipses) ────────────────────────────
        for ring in rings {
            let tilt = ring.tiltDegrees * .pi / 180.0
            drawTrack(&ctx, cx: cx, cy: cy, a: a, b: b, tilt: tilt,
                      color: config.colors[ring.colorIndex % config.colors.count])
        }

        // ── 2. Moons + comet tails ───────────────────────────────────────────
        for ring in rings {
            let tilt  = ring.tiltDegrees * .pi / 180.0
            let color = config.colors[ring.colorIndex % config.colors.count]
            drawMoon(&ctx, cx: cx, cy: cy, a: a, b: b, tilt: tilt,
                     angle: ring.angularSpeed * t, color: color)
        }

        // ── 3. Central sun ───────────────────────────────────────────────────
        let sunPulse = 1.0 + 0.08 * sin(t * 2.5)
        let sunR     = halfSize * 0.085 * sunPulse
        drawSun(&ctx, cx: cx, cy: cy, radius: sunR, colors: config.colors)
    }

    // ── Helpers ──────────────────────────────────────────────────────────────

    /// Thin, dim, stroked ellipse that shows the orbit path.
    private func drawTrack(_ ctx: inout GraphicsContext,
                           cx: Double, cy: Double,
                           a: Double, b: Double, tilt: Double,
                           color: Color) {
        var path = Path()
        let steps = 90
        for i in 0 ... steps {
            let angle = .pi * 2.0 * Double(i) / Double(steps)
            let pt = ellipsePoint(cx: cx, cy: cy, a: a, b: b, tilt: tilt, angle: angle)
            if i == 0 { path.move(to: pt) } else { path.addLine(to: pt) }
        }
        path.closeSubpath()
        ctx.stroke(path, with: .color(color.opacity(0.18)), lineWidth: config.lineWidth)
    }

    /// Bright moon head + N-step fading ghost tail (comet effect).
    private func drawMoon(_ ctx: inout GraphicsContext,
                          cx: Double, cy: Double,
                          a: Double, b: Double, tilt: Double,
                          angle: Double, color: Color) {
        let moonR = 6.0 * config.lineWidth

        // Tail — ghost copies at decreasing angular offsets behind the head
        for step in 1 ... tailSteps {
            let fraction    = Double(tailSteps - step + 1) / Double(tailSteps)
            let tailAngle   = angle - Double(step) * 0.075
            let pt          = ellipsePoint(cx: cx, cy: cy, a: a, b: b, tilt: tilt, angle: tailAngle)
            let ghostRadius = moonR * fraction * 0.75

            ctx.drawLayer { ghost in
                ghost.addFilter(.blur(radius: ghostRadius * 1.2))
                ghost.opacity = fraction * 0.38
                ghost.fill(ellipseRect(pt.x, pt.y, ghostRadius), with: .color(color))
            }
        }

        // Moon head — glow halo + bright white core
        let headPt = ellipsePoint(cx: cx, cy: cy, a: a, b: b, tilt: tilt, angle: angle)

        ctx.drawLayer { glow in
            glow.addFilter(.blur(radius: moonR * 1.8))
            glow.opacity = 0.75
            glow.fill(ellipseRect(headPt.x, headPt.y, moonR * 2.4), with: .color(color))
        }
        ctx.fill(ellipseRect(headPt.x, headPt.y, moonR), with: .color(.white))
    }

    /// Multi-layer corona glow + a bright white hot-spot.
    private func drawSun(_ ctx: inout GraphicsContext,
                         cx: Double, cy: Double,
                         radius: Double, colors: [Color]) {
        ctx.drawLayer { corona in
            corona.addFilter(.blur(radius: radius * 2.8))
            corona.opacity = 0.45
            corona.fill(ellipseRect(cx, cy, radius * 2.2), with: .color(colors.first ?? .yellow))
        }
        ctx.drawLayer { inner in
            inner.addFilter(.blur(radius: radius * 1.0))
            inner.opacity = 0.70
            inner.fill(ellipseRect(cx, cy, radius * 1.4), with: .color(.white))
        }
        ctx.fill(ellipseRect(cx, cy, radius), with: .color(.white))
    }

    // ── Math ──────────────────────────────────────────────────────────────────

    /// Returns the 2-D point on a tilted ellipse at a given parametric angle.
    /// Tilt rotates the ellipse around the Z-axis (in the drawing plane).
    private func ellipsePoint(cx: Double, cy: Double,
                              a: Double, b: Double,
                              tilt: Double, angle: Double) -> CGPoint {
        let lx = a * cos(angle)
        let ly = b * sin(angle)
        return CGPoint(
            x: cx + lx * cos(tilt) - ly * sin(tilt),
            y: cy + lx * sin(tilt) + ly * cos(tilt)
        )
    }

    @inline(__always)
    private func ellipseRect(_ cx: Double, _ cy: Double, _ r: Double) -> Path {
        Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2))
    }
}

// MARK: - Preview

#Preview("Eclipse — Dark") {
    ZStack {
        Color.loaderInk.ignoresSafeArea()
        EclipseLoader(
            config: LoaderConfiguration(
                size:      260,
                colors:    [.loaderRose, .loaderViolet, .loaderCyan, .white],
                speed:     1.0,
                lineWidth: 2.5,
                style:     .eclipse
            ),
            isAnimating: true
        )
    }
}
