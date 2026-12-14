import SwiftUI
import HuemanBarKit

/// Corner radii on the 4 pt grid.
enum HuemanRadius {
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let scene: CGFloat = 20
}

/// Typography roles for HuemanBar surfaces.
enum HuemanTypography {
    static var heroTitle: Font { .system(size: 22, weight: .semibold) }
    static var phaseTitle: Font { .system(size: 38, weight: .semibold, design: .rounded) }
    static var sectionTitle: Font { .system(size: 16, weight: .semibold) }
    static var presetName: Font { .system(size: 14, weight: .semibold) }
    static var eyebrow: Font { .system(size: 11, weight: .semibold) }
    static var metric: Font { .title3.weight(.bold).monospacedDigit() }
    static var metricCaption: Font { .caption.monospacedDigit() }
}

/// Semantic colors — define hex only here, never in views.
enum HuemanSemantic {
    static var selectionFill: Color { Palette.accent.opacity(0.10) }
    static var canvas: Color { Color(light: 0xF7F7F8, dark: 0x18191C) }
    static var panel: Color { Color(light: 0xFFFFFF, dark: 0x23252A) }
    static var shade: Color { Color(light: 0x102542, dark: 0x000000).opacity(0.06) }
    static var selectionStroke: Color { Palette.accent }
    static var selectionMutedFill: Color { Color.primary.opacity(0.06) }
    static var cardStroke: Color { Color.primary.opacity(0.08) }

    static var kelvinWarm: Color { Color(light: 0xC2410C, dark: 0xFFB87A) }
    static var kelvinCool: Color { Color(light: 0x0E7490, dark: 0x8BE9F5) }
    static var kelvinMetric: Color { Palette.accentText }
    static var statusPaused: Color { .secondary }
    static var statusActive: Color { Palette.accentText }
    static var chartKelvin: Color { kelvinWarm }
    static var chartBrightness: Color { kelvinCool.opacity(0.85) }

    static var breakActive: Color { Color(light: 0x0F7A55, dark: 0x8EEBC4) }
}

/// Pigments for the illustrated landscape. The app controls use the selected Mac accent.
struct SkyPalette {
    let zenith, middle, horizon, sun, glow, distant, near, water: Color
    static let ink = Color(hex: 0x102542)
    static let shore = Color(hex: 0x0A1D32)

    init(phase: CircadianPhase) {
        let colors: [UInt32]
        switch phase {
        case .day:
            colors = [0x4183AB, 0xA5D9DF, 0xFDE2A4, 0xFFFAE5, 0xFFDE97, 0x749DAB, 0x305C73, 0x49889C]
        case .night:
            colors = [0x485280, 0xD37D89, 0xFFC078, 0xFFF1C7, 0xFF934F, 0xA35A72, 0x513F62, 0xBC6570]
        case .sleep:
            colors = [0x121B43, 0x394E8A, 0x9A94CA, 0xE8F2FF, 0xAFC7FF, 0x414D83, 0x2F395D, 0x495B96]
        }
        zenith = Color(hex: colors[0])
        middle = Color(hex: colors[1])
        horizon = Color(hex: colors[2])
        sun = Color(hex: colors[3])
        glow = Color(hex: colors[4])
        distant = Color(hex: colors[5])
        near = Color(hex: colors[6])
        water = Color(hex: colors[7])
    }
}
