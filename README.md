


# Premium Loading Animation — SwiftUI

A production-quality loading animation library built entirely in SwiftUI, targeting iOS 18+.  Three distinct styles share a common compositing architecture and are fully configurable.

---

## Loader Styles

### Aurora
Soft chromatic particles orbit a nebula-like glowing core on three concentric rings.  Each ring spins at a different angular velocity (two clockwise, one counter-clockwise), and a `sin(orbitAngle)` depth factor modulates particle brightness to simulate 3-D perspective in 2-D.

### Eclipse
Three orbital rings drawn as perspective-foreshortened tilted ellipses (semi-minor ≈ 38 % of semi-major), arranged at 0°, 60°, and 120° tilt angles to mimic 3-D orbital planes.  Each ring carries a luminous moon that leaves a fading comet tail — rendered as N ghost copies at decreasing angular offsets, each geometrically smaller and lower in opacity.

### Prism
A three-layer particle lattice where each layer counter-rotates slightly against a master angle, producing chromatic shear.  Every particle's hue is computed as `layerOffset + globalHueShift + (i / count)`, creating a rainbow that advances continuously in time and wraps the colour wheel, referencing how a prism disperses white light.  The centre diamond shape rotates at a higher frequency and follows the global hue shift.

---

## Architecture

```
Loading Animation/
├── Loading_AnimationApp.swift
├── ViewModels/
│   └── LoaderViewModel.swift          @Observable MVVM controller
├── Components/
│   ├── AuroraLoader.swift             Style 1 — orbital nebula
│   ├── EclipseLoader.swift            Style 2 — tilted orbital rings + moons
│   └── PrismLoader.swift              Style 3 — chromatic particle lattice
├── Views/
│   ├── ContentView.swift              Root screen + background
│   ├── LoaderStageView.swift          Glass card frame + style switcher
│   └── ControlPanelView.swift         Picker / slider / start-stop
└── Utilities/
    ├── LoaderConstants.swift          Centralised layout + speed + animation constants
    ├── LoaderStyle.swift              LoaderStyle enum + LoaderConfiguration model
    ├── Color+LoaderPalette.swift      Custom semantic colour tokens
    ├── View+Glassmorphism.swift       GlassPanelModifier + PremiumButtonStyle
    └── View+GlowEffect.swift          GlowEffectModifier (layered shadow glow)
```

---

## Animation Techniques

| Technique | Where used |
|-----------|-----------|
| `TimelineView(.animation(paused:))` | All loaders — drives 60 fps Canvas updates; pausing freezes the last frame at zero CPU cost |
| `Canvas` + `GraphicsContext.drawLayer` | All loaders — isolates blur filters so glow does not bleed between elements |
| Parametric sin/cos orbital positions | All loaders — positions computed analytically from elapsed time, no `@State` timers |
| `sin(orbitAngle)` depth factor | Aurora, Prism — simulates 3-D perspective without transforms |
| Tilted ellipse equation | Eclipse — creates the illusion of 3-D orbital planes projected to 2-D |
| N-step ghost tail | Eclipse — comet trail drawn as geometrically diminishing ghost copies |
| HSB hue shift over time | Prism — `Color(hue:saturation:brightness:)` with animated offset drives the rainbow |
| `.asymmetric` transition | `LoaderStageView` — outgoing loader scales up + fades; incoming scales up from 82 % |
| `sensoryFeedback` (SwiftUI, no UIKit) | `ControlPanelView` — impact on start, light on stop, selection on style change |

---

## Customisation

`LoaderConfiguration` exposes four parameters consumed by all loader components:

```swift
LoaderConfiguration(
    size:      260,            // CGFloat — loader canvas size in points
    colors:    [.cyan, .purple, .pink, .mint],  // [Color] — palette (min 2)
    speed:     1.0,            // Double  — time multiplier (0.35 – 2.25)
    lineWidth: 2.5,            // CGFloat — ring track stroke and moon size
    style:     .aurora         // LoaderStyle — which loader to render
)
```

Drop any loader directly into your own view:

```swift
AuroraLoader(
    config: LoaderConfiguration(size: 120, colors: [.blue, .purple], speed: 1.2,
                                lineWidth: 2, style: .aurora),
    isAnimating: true
)
```

---

## Accessibility

- **VoiceOver** — every loader has `.accessibilityLabel` sourced from `LoaderStyle.accessibilityDescription`, and the start/stop button has distinct `.accessibilityHint` strings for each state.
- **Reduce Motion** — `@Environment(\.accessibilityReduceMotion)` pauses the `TimelineView` immediately when the system setting is active, rendering a static snapshot of the loader without any motion.
- **Dynamic Type** — the control panel uses system-relative font styles (`.caption`, `.headline`) so labels scale with user font preferences.

---

## Requirements

- iOS 18+ / Xcode 16+
- Swift 5.10+
- SwiftUI only (zero UIKit dependencies)
