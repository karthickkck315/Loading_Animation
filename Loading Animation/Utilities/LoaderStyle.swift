//
//  LoaderStyle.swift
//  Loading Animation
//
//  Created by Codex on 22/06/26.
//

import SwiftUI

enum LoaderStyle: String, CaseIterable, Identifiable {
    case aurora = "Aurora"
    case eclipse = "Eclipse"
    case prism = "Prism"

    var id: Self { self }

    var particleCount: Int {
        switch self {
        case .aurora: 8
        case .eclipse: 10
        case .prism: 12
        }
    }

    var radiusMultiplier: CGFloat {
        switch self {
        case .aurora: 0.34
        case .eclipse: 0.38
        case .prism: 0.31
        }
    }

    var angularVelocity: Double {
        switch self {
        case .aurora: 0.92
        case .eclipse: 0.74
        case .prism: 1.18
        }
    }

    var centerSymbol: String {
        switch self {
        case .aurora: "sparkle"
        case .eclipse: "circle.dashed"
        case .prism: "diamond"
        }
    }

    var accessibilityDescription: String {
        switch self {
        case .aurora:
            "Aurora loader with soft orbiting color particles."
        case .eclipse:
            "Eclipse loader with precise orbital rings and luminous moons."
        case .prism:
            "Prism loader with layered chromatic particles and shifting depth."
        }
    }
}

struct LoaderConfiguration {
    var size: CGFloat
    var colors: [Color]
    var speed: Double
    var lineWidth: CGFloat
    var style: LoaderStyle

    static let preview = LoaderConfiguration(
        size: LoaderConstants.Layout.loaderSize,
        colors: [.cyan, .blue, .purple, .pink],
        speed: LoaderConstants.Speed.defaultValue,
        lineWidth: LoaderConstants.Layout.lineWidth,
        style: .aurora
    )
}
