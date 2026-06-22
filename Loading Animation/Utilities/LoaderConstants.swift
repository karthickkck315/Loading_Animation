//
//  LoaderConstants.swift
//  Loading Animation
//
//  Created by Codex on 22/06/26.
//

import SwiftUI

enum LoaderConstants {
    enum Layout {
        static let loaderSize: CGFloat = 260
        static let compactLoaderSize: CGFloat = 220
        static let controlCornerRadius: CGFloat = 28
        static let panelSpacing: CGFloat = 24
        static let lineWidth: CGFloat = 2.5
    }

    enum Speed {
        static let minimum: Double = 0.35
        static let maximum: Double = 2.25
        static let defaultValue: Double = 1
    }

    enum Animation {
        static let spring = SwiftUI.Animation.spring(response: 0.55, dampingFraction: 0.78, blendDuration: 0.15)
        static let quickSpring = SwiftUI.Animation.spring(response: 0.32, dampingFraction: 0.74, blendDuration: 0.08)
    }
}
