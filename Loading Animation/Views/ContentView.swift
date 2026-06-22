//
//  ContentView.swift
//  Loading Animation
//
//  Root screen. Owns the single LoaderViewModel instance and composes
//  LoaderStageView + ControlPanelView into a scrollable layout that adapts
//  to both Light and Dark Mode.
//

import SwiftUI

struct ContentView: View {

    @State private var viewModel = LoaderViewModel()
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack {
            backgroundLayer
            ScrollView(showsIndicators: false) {
                VStack(spacing: LoaderConstants.Layout.panelSpacing) {
                    header
                    LoaderStageView(viewModel: viewModel)
                    ControlPanelView(viewModel: viewModel)
                    styleDescription
                }
                .padding(.horizontal, 20)
                .padding(.top, 28)
                .padding(.bottom, 48)
            }
        }
        .ignoresSafeArea(edges: .bottom)
    }

    // MARK: - Background

    private var backgroundLayer: some View {
        ZStack {
            (colorScheme == .dark ? Color.loaderInk : Color.loaderMist)

            // Ambient gradient blobs — adapt opacity to colour scheme
            let blobOpacity: Double = colorScheme == .dark ? 0.18 : 0.10

            Circle()
                .fill(.loaderViolet.opacity(blobOpacity))
                .blur(radius: 90)
                .frame(width: 340, height: 340)
                .offset(x: -90, y: -150)

            Circle()
                .fill(.loaderCyan.opacity(blobOpacity * 0.8))
                .blur(radius: 110)
                .frame(width: 300, height: 300)
                .offset(x: 110, y: 210)

            Circle()
                .fill(.loaderRose.opacity(blobOpacity * 0.55))
                .blur(radius: 80)
                .frame(width: 220, height: 220)
                .offset(x: 60, y: -260)
        }
        .ignoresSafeArea()
    }

    // MARK: - Header

    private var header: some View {
        VStack(spacing: 6) {
            Text("Premium Loader")
                .font(.title2.weight(.bold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.loaderCyan, .loaderViolet, .loaderRose],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .glowEffect(color: .loaderViolet, radius: 10, opacity: 0.40)

            Text("SwiftUI  •  iOS 18+  •  60 FPS")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.bottom, 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Premium Loader. SwiftUI, iOS 18+, 60 FPS.")
    }

    // MARK: - Style description badge

    private var styleDescription: some View {
        Text(viewModel.selectedStyle.accessibilityDescription)
            .font(.caption)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .glassPanel(cornerRadius: 16)
            .animation(LoaderConstants.Animation.spring, value: viewModel.selectedStyle)
    }
}

// MARK: - Preview

#Preview("Light Mode") {
    ContentView()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    ContentView()
        .preferredColorScheme(.dark)
}
