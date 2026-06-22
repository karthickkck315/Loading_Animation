//
//  View+Glassmorphism.swift
//  Loading Animation
//
//  Created by Codex on 22/06/26.
//

import SwiftUI

struct GlassPanelModifier: ViewModifier {
    var cornerRadius: CGFloat = LoaderConstants.Layout.controlCornerRadius
    var borderOpacity: Double = 0.34

    func body(content: Content) -> some View {
        content
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                .white.opacity(borderOpacity),
                                .white.opacity(0.05),
                                .white.opacity(borderOpacity * 0.45)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            }
            .shadow(color: .black.opacity(0.18), radius: 28, x: 0, y: 18)
            .shadow(color: .white.opacity(0.10), radius: 8, x: -4, y: -4)
    }
}

struct PremiumButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.weight(.semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background {
                Capsule(style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [.loaderCyan, .loaderViolet, .loaderRose],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay {
                        Capsule(style: .continuous)
                            .stroke(.white.opacity(0.35), lineWidth: 1)
                    }
                    .shadow(color: .loaderViolet.opacity(configuration.isPressed ? 0.18 : 0.36), radius: configuration.isPressed ? 10 : 20, y: configuration.isPressed ? 4 : 12)
            }
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(LoaderConstants.Animation.quickSpring, value: configuration.isPressed)
    }
}

extension View {
    func glassPanel(cornerRadius: CGFloat = LoaderConstants.Layout.controlCornerRadius) -> some View {
        modifier(GlassPanelModifier(cornerRadius: cornerRadius))
    }
}
