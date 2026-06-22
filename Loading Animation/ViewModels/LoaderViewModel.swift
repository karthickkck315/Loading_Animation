//
//  LoaderViewModel.swift
//  Loading Animation
//
//  MVVM ViewModel — owns all animation state and business logic.
//  Haptic feedback is triggered via SwiftUI's .sensoryFeedback modifier
//  in the View layer so this file stays UIKit-free.
//

import SwiftUI

@Observable
final class LoaderViewModel {

    // MARK: - Published state

    var isAnimating: Bool   = false
    var speed: Double       = LoaderConstants.Speed.defaultValue
    var selectedStyle: LoaderStyle = .aurora

    // MARK: - Derived

    /// Human-readable button label that flips with animation state.
    var buttonLabel: String { isAnimating ? "Stop" : "Start" }

    /// Full configuration snapshot consumed by the loader components.
    var configuration: LoaderConfiguration {
        LoaderConfiguration(
            size:      LoaderConstants.Layout.loaderSize,
            colors:    palette(for: selectedStyle),
            speed:     speed,
            lineWidth: LoaderConstants.Layout.lineWidth,
            style:     selectedStyle
        )
    }

    // MARK: - Intents

    func toggleAnimation() {
        withAnimation(LoaderConstants.Animation.spring) {
            isAnimating.toggle()
        }
    }

    func select(style: LoaderStyle) {
        guard style != selectedStyle else { return }
        withAnimation(LoaderConstants.Animation.spring) {
            selectedStyle = style
        }
    }

    // MARK: - Private helpers

    /// Each style gets a curated color palette so the loaders look distinct.
    private func palette(for style: LoaderStyle) -> [Color] {
        switch style {
        case .aurora:  [.loaderCyan,  .loaderViolet, .loaderMint,  .loaderAmber]
        case .eclipse: [.loaderRose,  .loaderViolet, .loaderCyan,  .white]
        case .prism:   [.loaderAmber, .loaderRose,   .loaderViolet, .loaderCyan, .loaderMint]
        }
    }
}
