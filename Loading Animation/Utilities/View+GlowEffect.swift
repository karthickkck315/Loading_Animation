//
//  View+GlowEffect.swift
//  Loading Animation
//
//  Reusable ViewModifier that composites two layered drop shadows to
//  simulate a soft glow around any SwiftUI view.  Two radii are used so
//  the glow has a bright inner halo and a wider, softer outer bloom.
//

import SwiftUI

// MARK: - GlowEffectModifier

struct GlowEffectModifier: ViewModifier {
    var color: Color
    var radius: CGFloat
    var opacity: Double

    func body(content: Content) -> some View {
        content
            // Outer bloom — wide and very faint
            .shadow(color: color.opacity(opacity * 0.50), radius: radius * 1.8)
            // Inner halo — tighter and brighter
            .shadow(color: color.opacity(opacity),        radius: radius * 0.6)
    }
}

// MARK: - View extension

extension View {
    /// Applies a layered soft-glow effect around the view.
    ///
    /// - Parameters:
    ///   - color:   The glow tint.
    ///   - radius:  Base blur radius for the inner halo.  The outer bloom uses 1.8×.
    ///   - opacity: Peak opacity of the inner halo; the outer bloom is 50 % of this.
    func glowEffect(color: Color = .white,
                    radius: CGFloat = 8,
                    opacity: Double = 0.6) -> some View {
        modifier(GlowEffectModifier(color: color, radius: radius, opacity: opacity))
    }
}
