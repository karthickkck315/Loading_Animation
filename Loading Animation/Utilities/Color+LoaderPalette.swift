//
//  Color+LoaderPalette.swift
//  Loading Animation
//
//  Created by Codex on 22/06/26.
//

import SwiftUI

// MARK: - Color palette

extension Color {
    static let loaderInk    = Color(red: 0.05, green: 0.07, blue: 0.12)
    static let loaderMist   = Color(red: 0.94, green: 0.97, blue: 1)
    static let loaderViolet = Color(red: 0.56, green: 0.35, blue: 1)
    static let loaderCyan   = Color(red: 0.17, green: 0.86, blue: 1)
    static let loaderRose   = Color(red: 1,    green: 0.36, blue: 0.67)
    static let loaderMint   = Color(red: 0.31, green: 1,    blue: 0.72)
    static let loaderAmber  = Color(red: 1,    green: 0.72, blue: 0.28)
}

// MARK: - ShapeStyle dot-shorthand support
//
// Swift resolves `.loaderViolet` by looking for a static member on the
// *expected* type.  In `Circle().fill(.loaderViolet)` the expected type is
// `some ShapeStyle`, so Swift searches ShapeStyle — and finds nothing.
// Adding this constrained extension (the same pattern SwiftUI uses for
// Color.red / .blue / etc.) makes the dot shorthand compile in any
// ShapeStyle context, including fill(), stroke(), tint(), and gradients.
extension ShapeStyle where Self == Color {
    static var loaderInk:    Color { Color(red: 0.05, green: 0.07, blue: 0.12) }
    static var loaderMist:   Color { Color(red: 0.94, green: 0.97, blue: 1) }
    static var loaderViolet: Color { Color(red: 0.56, green: 0.35, blue: 1) }
    static var loaderCyan:   Color { Color(red: 0.17, green: 0.86, blue: 1) }
    static var loaderRose:   Color { Color(red: 1,    green: 0.36, blue: 0.67) }
    static var loaderMint:   Color { Color(red: 0.31, green: 1,    blue: 0.72) }
    static var loaderAmber:  Color { Color(red: 1,    green: 0.72, blue: 0.28) }
}
