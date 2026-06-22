//
//  AuroraLoader.swift
//  Loading Animation
//
//  Style: Aurora — soft chromatic particles orbiting a nebula-like glowing core.
//
//  Animation technique:
//  ┌─────────────────────────────────────────────────────────────────────────┐
//  │  TimelineView drives a Canvas at 60 fps.  All positions are computed    │
//  │  analytically from elapsed time (no @State timers), so the animation   │
//  │  freezes cleanly when paused and resumes without a visible jump.        │
//  │                                                                         │
//  │  Three concentric orbit rings rotate at different angular velocities    │
//  │  (two clockwise, one counter-clockwise).  Each particle's brightness   │
//  │  varies as sin(orbitAngle), simulating depth without 3-D transforms.   │
//  │                                                                         │
//  │  Glow is achieved via GraphicsContext.drawLayer { ctx.addFilter(.blur) }│
//  │  which composites a blurred, low-opacity copy underneath each particle. │
//  └─────────────────────────────────────────────────────────────────────────┘
//

import SwiftUI

// MARK: - AuroraLoader

struct AuroraLoader: View {

    let config: LoaderConfiguration
    let isAnimating: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // Each ring: orbit radius (as fraction of half-size), angular speed (rad/s),
    // particle count, color-palette offset, and dot radius in pts.
    private struct OrbitRing {
        let radiusFactor: CGFloat
        let angularSpeed: Double   // positive = clockwise, negative = CCW
        let particleCount: Int
        let colorOffset: Int
        let dotRadius: CGFloat
    }

    private let rings: [OrbitRing] = [
        OrbitRing(radiusFactor: 0.22, angularSpeed:  1.15, particleCount: 6, colorOffset: 0, dotRadius: 9.0),
        OrbitRing(radiusFactor: 0.36, angularSpeed: -0.78, particleCount: 8, colorOffset: 1, dotRadius: 7.0),
        OrbitRing(radiusFactor: 0.49, angularSpeed:  0.54, particleCount: 5, colorOffset: 2, dotRadius: 10.0),
    ]

    // MARK: Body

    var body: some View {
        // Pausing the timeline keeps the last-drawn frame frozen with zero CPU cost.
        TimelineView(.animation(paused: !isAnimating || reduceMotion)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate * config.speed
            Canvas(opaque: false, colorMode: .linear, rendersAsynchronously: false) { ctx, size in
                drawAurora(&ctx, size: size, t: t)
            }
        }
        .frame(width: config.size, height: config.size)
        .accessibilityLabel(LoaderStyle.aurora.accessibilityDescription)
        .accessibilityAddTraits(.isImage)
    }

    // MARK: - Canvas drawing

    private func drawAurora(_ ctx: inout GraphicsContext, size: CGSize, t: Double) {
        let cx = size.width  / 2
        let cy = size.height / 2
        let halfSize = min(size.width, size.height) / 2

        // ── 1. Pulsing nebula core ────────────────────────────────────────────
        let pulseScale = 1.0 + 0.12 * sin(t * 1.8)
        let coreRadius = halfSize * 0.13 * pulseScale
        drawCore(&ctx, cx: cx, cy: cy, radius: coreRadius, colors: config.colors)

        // ── 2. Orbit rings ────────────────────────────────────────────────────
        for ring in rings {
            let orbitRadius = halfSize * ring.radiusFactor
            for i in 0 ..< ring.particleCount {
                // Evenly-spaced base angle + time-driven rotation
                let baseAngle = .pi * 2.0 * Double(i) / Double(ring.particleCount)
                let angle     = baseAngle + ring.angularSpeed * t

                // sin(angle) ∈ [−1, 1]: map to "depth factor" [0, 1].
                // Particles at the bottom appear nearer (brighter, larger).
                let depth   = (sin(angle) + 1.0) / 2.0
                let scale   = 0.50 + 0.50 * depth
                let opacity = 0.40 + 0.60 * depth

                let px = cx + orbitRadius * cos(angle)
                let py = cy + orbitRadius * sin(angle)

                let colorIndex = (i + ring.colorOffset) % config.colors.count
                drawParticle(&ctx,
                             x: px, y: py,
                             radius: ring.dotRadius * scale,
                             color: config.colors[colorIndex],
                             opacity: opacity)
            }
        }
    }

    // ── Helpers ──────────────────────────────────────────────────────────────

    /// Multi-layer radial glow composited from outer haze → mid ring → white core.
    private func drawCore(_ ctx: inout GraphicsContext,
                          cx: Double, cy: Double,
                          radius: Double, colors: [Color]) {
        // Outer ambient haze
        ctx.drawLayer { h in
            h.addFilter(.blur(radius: radius * 3.2))
            h.opacity = 0.30
            let r = radius * 2.8
            h.fill(ellipseRect(cx, cy, r), with: .color(colors.first ?? .cyan))
        }
        // Mid glow ring in a complementary palette color
        ctx.drawLayer { g in
            g.addFilter(.blur(radius: radius * 1.4))
            g.opacity = 0.60
            let r = radius * 1.7
            g.fill(ellipseRect(cx, cy, r), with: .color(colors[1 % colors.count]))
        }
        // Sharp white hot-spot
        ctx.fill(ellipseRect(cx, cy, radius), with: .color(.white.opacity(0.95)))
    }

    /// Particle = blurred glow halo beneath a sharp core circle.
    private func drawParticle(_ ctx: inout GraphicsContext,
                              x: Double, y: Double,
                              radius: Double, color: Color, opacity: Double) {
        ctx.drawLayer { glow in
            glow.addFilter(.blur(radius: radius * 1.6))
            glow.opacity = opacity * 0.55
            glow.fill(ellipseRect(x, y, radius * 2.4), with: .color(color))
        }
        ctx.opacity = opacity
        ctx.fill(ellipseRect(x, y, radius), with: .color(color))
        ctx.opacity = 1.0
    }

    @inline(__always)
    private func ellipseRect(_ cx: Double, _ cy: Double, _ r: Double) -> Path {
        Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2))
    }
}

// MARK: - Preview

#Preview("Aurora — Dark") {
    ZStack {
        Color.loaderInk.ignoresSafeArea()
        AuroraLoader(config: .preview, isAnimating: true)
    }
}
