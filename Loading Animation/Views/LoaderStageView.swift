//
//  LoaderStageView.swift
//  Loading Animation
//
//  The stage card that frames the active loader.
//  Style transitions use .opacity + .scale so there is never a "pop" when
//  switching — the outgoing loader fades and shrinks while the incoming one
//  fades and grows simultaneously.
//

import SwiftUI

struct LoaderStageView: View {

    let viewModel: LoaderViewModel

    // Consistent card size regardless of loader internal size
    private var cardSize: CGFloat {
        LoaderConstants.Layout.loaderSize + 64
    }

    var body: some View {
        ZStack {
            // ── Glassmorphism card background ─────────────────────────────────
            RoundedRectangle(cornerRadius: LoaderConstants.Layout.controlCornerRadius, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay {
                    RoundedRectangle(cornerRadius: LoaderConstants.Layout.controlCornerRadius, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    .white.opacity(0.38),
                                    .white.opacity(0.05),
                                    .white.opacity(0.18),
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                }
                .shadow(color: .black.opacity(0.22), radius: 32, x: 0, y: 20)
                .shadow(color: .white.opacity(0.06), radius: 8, x: -4, y: -4)

            // ── Active loader — keyed so SwiftUI replaces the view on style ─
            // The `.id()` forces full removal + insertion of the view tree,
            // enabling the cross-dissolve transition between loader types.
            Group {
                switch viewModel.selectedStyle {
                case .aurora:
                    AuroraLoader(config: viewModel.configuration,
                                 isAnimating: viewModel.isAnimating)
                case .eclipse:
                    EclipseLoader(config: viewModel.configuration,
                                  isAnimating: viewModel.isAnimating)
                case .prism:
                    PrismLoader(config: viewModel.configuration,
                                isAnimating: viewModel.isAnimating)
                }
            }
            .id(viewModel.selectedStyle)
            .transition(
                .asymmetric(
                    insertion: .opacity.combined(with: .scale(scale: 0.82)),
                    removal:   .opacity.combined(with: .scale(scale: 1.10))
                )
            )
            .animation(LoaderConstants.Animation.spring, value: viewModel.selectedStyle)
        }
        .frame(width: cardSize, height: cardSize)
    }
}

// MARK: - Preview

#Preview {
    @Previewable @State var vm = LoaderViewModel()
    ZStack {
        Color.loaderInk.ignoresSafeArea()
        LoaderStageView(viewModel: vm)
            .onAppear { vm.isAnimating = true }
    }
}
