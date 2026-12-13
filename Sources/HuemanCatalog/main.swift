import Foundation
import HuemanBarKit

// The desktop distribution carries this small export, so end users don't need Swift.
// Keep floating-point values and preset targets in HuemanBarKit.
let encoder = JSONEncoder()
encoder.outputFormatting = [.sortedKeys]

func json<T: Encodable>(_ value: T) throws -> String {
    String(decoding: try encoder.encode(value), as: UTF8.self)
}

if CommandLine.arguments.contains("--samples") {
    // Cross-check interpolation with the desktop runtime, including half transitions.
    for preset in FilterPresetType.allCases {
        for tier in ProtectionTier.allCases {
            for minute in stride(from: 0, to: 1440, by: 15) {
                let sample = CircadianScheduler.evaluate(
                    hourOfDay: Double(minute) / 60,
                    spec: preset.specification(for: tier), schedule: CircadianScheduleConfig()
                )
                print(preset.rawValue, tier.rawValue, minute, sample.phase.rawValue, sample.kelvin, sample.brightnessPercent)
            }
        }
    }
} else {
    var entries = [String]()
    for preset in FilterPresetType.allCases {
        let curves = Dictionary(uniqueKeysWithValues: ProtectionTier.allCases.map {
            ($0.rawValue, preset.specification(for: $0))
        })
        entries.append("    \(try json(preset.rawValue)): \(try json(curves))")
    }
    let colors = try KelvinLUT.table.map { try json([$0.0, $0.1, $0.2]) }
    print("""
    {
      "presets": {
    \(entries.joined(separator: ",\n"))
      },
      "rgb": [
        \(colors.joined(separator: ",\n    "))
      ]
    }
    """)
}
