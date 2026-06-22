//
//  ControlPanelView.swift
//  Loading Animation
//
//  Glass-card control panel: style picker, speed slider, start/stop button.
//  Haptic feedback is handled here via .sensoryFeedback — pure SwiftUI,
//  no UIKit import required.
//

import SwiftUI

struct ControlPanelView: View {

    // @Bindable gives us $viewModel.speed binding on an @Observable object
    // without making the property a @State — the ViewModel is still owned
    // by the parent ContentView.
    @Bindable var viewModel: LoaderViewModel

    var body: some View {
        VStack(spacing: 20) {
            stylePicker
            Divider().overlay(Color.white.opacity(0.12))
            speedControl
            Divider().overlay(Color.white.opacity(0.12))
            startStopButton
        }
        .padding(24)
        .glassPanel()
        // Haptic when start/stop toggles
        .sensoryFeedback(trigger: viewModel.isAnimating) { _, newValue in
            newValue ? .impact(weight: .medium) : .impact(weight: .light)
        }
        // Haptic on style selection change
        .sensoryFeedback(.selection, trigger: viewModel.selectedStyle)
    }

    // MARK: - Style Picker

    private var stylePicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Style", systemImage: "sparkles")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)

            Picker("Loader Style", selection: styleBinding) {
                ForEach(LoaderStyle.allCases) { style in
                    Text(style.rawValue).tag(style)
                }
            }
            .pickerStyle(.segmented)
            .accessibilityLabel("Loader style")
            .accessibilityHint("Choose between Aurora, Eclipse, and Prism animations.")
        }
    }

    /// Custom Binding routes selection through the ViewModel's withAnimation call.
    private var styleBinding: Binding<LoaderStyle> {
        Binding(
            get: { viewModel.selectedStyle },
            set: { viewModel.select(style: $0) }
        )
    }

    // MARK: - Speed Slider

    private var speedControl: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("Speed", systemImage: "gauge.open.with.lines.needle.67percent")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
                Spacer()
                Text(String(format: "%.1f×", viewModel.speed))
                    .font(.caption.monospacedDigit().weight(.semibold))
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }

            Slider(
                value: $viewModel.speed,
                in: LoaderConstants.Speed.minimum ... LoaderConstants.Speed.maximum,
                step: 0.05
            )
            .tint(.loaderViolet)
            .accessibilityLabel("Animation speed")
            .accessibilityValue(String(format: "%.1f times", viewModel.speed))
        }
    }

    // MARK: - Start / Stop Button

    private var startStopButton: some View {
        Button(viewModel.buttonLabel) {
            viewModel.toggleAnimation()
        }
        .buttonStyle(PremiumButtonStyle())
        .accessibilityLabel(viewModel.isAnimating ? "Stop animation" : "Start animation")
        .accessibilityHint(viewModel.isAnimating
            ? "Pauses the loading animation."
            : "Begins the loading animation.")
    }
}

// MARK: - Preview

#Preview {
    @Previewable @State var vm = LoaderViewModel()
    ZStack {
        Color.loaderInk.ignoresSafeArea()
        ControlPanelView(viewModel: vm)
            .padding(20)
    }
}
