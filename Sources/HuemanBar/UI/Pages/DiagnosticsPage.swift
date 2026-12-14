import HuemanBarKit
import SwiftUI

struct DiagnosticsPage: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let engine = DisplayGammaEngine.shared
        let tables = engine.lastTables
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "—"

        VStack(alignment: .leading, spacing: Space.lg) {
            HuemanSurface {
                VStack(alignment: .leading, spacing: Space.lg) {
                    HStack {
                        Text("Display output").font(HuemanTypography.heroTitle)
                        Spacer()
                        HuemanStatusRow(state: model.effectiveState)
                    }
                    Divider()
                    HStack {
                        Text("Gamma curves").font(HuemanTypography.sectionTitle)
                        Spacer()
                        channel("Red", color: .red, values: tables.red)
                        channel("Green", color: .green, values: tables.green)
                        channel("Blue", color: .blue, values: tables.blue)
                    }
                    GammaCurveCanvas(tables: tables)
                        .frame(height: 156)
                        .accessibilityHidden(true)
                    HStack {
                        Text("Shadows")
                        Spacer()
                        Text("Midtones")
                        Spacer()
                        Text("Highlights")
                    }
                    .font(.caption).foregroundStyle(.secondary)
                }
            }
            .gridProbe("lut-curve-card", area: SidebarItem.diagnostics.rawValue)

            HuemanSurface {
                VStack(alignment: .leading, spacing: Space.lg) {
                    HStack {
                        Text("Connected displays").font(HuemanTypography.sectionTitle)
                        Spacer()
                        Button("Manage displays…") { model.sidebar = .displays }
                    }
                    ForEach(engine.connectedDisplays) { display in
                        HStack(spacing: Space.md) {
                            Image(systemName: display.isBuiltin ? "laptopcomputer" : "display")
                                .font(.title2).frame(width: 32).foregroundStyle(Palette.accentText)
                            Text(display.name).font(.body.weight(.medium))
                            Spacer()
                            Text(display.resolution).monospacedDigit().foregroundStyle(.secondary)
                            Text(model.profile(for: display).mode.shortTitle).frame(width: 80, alignment: .trailing)
                        }
                    }
                }
            }
            .gridProbe("displays-card", area: SidebarItem.diagnostics.rawValue)

            HuemanSurface {
                VStack(alignment: .leading, spacing: Space.md) {
                    Text("System").font(HuemanTypography.sectionTitle)
                    LabeledContent("Hueman", value: version)
                    LabeledContent("Gamma table", value: "\(tables.capacity) values per channel")
                    LabeledContent("Last update", value: engine.isSimulationMode ? "Simulated display" : engine.lastAppliedStatus)
                }
                .textSelection(.enabled)
            }
            .gridProbe("system-card", area: SidebarItem.diagnostics.rawValue)
        }
    }

    private func channel(_ name: String, color: Color, values: [Float]) -> some View {
        HStack(spacing: Space.xs) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(name)
            Text(String(format: "%.2f", values.last ?? 0)).monospacedDigit().foregroundStyle(.secondary)
        }
        .font(.callout)
        .accessibilityElement(children: .combine)
    }
}

struct GammaCurveCanvas: View {
    let tables: GammaTransferTables

    var body: some View {
        Canvas { context, size in
            for index in 0...4 {
                let p = CGFloat(index) / 4
                var grid = Path()
                grid.move(to: CGPoint(x: size.width * p, y: 0))
                grid.addLine(to: CGPoint(x: size.width * p, y: size.height))
                grid.move(to: CGPoint(x: 0, y: size.height * p))
                grid.addLine(to: CGPoint(x: size.width, y: size.height * p))
                context.stroke(grid, with: .color(.secondary.opacity(0.18)), lineWidth: 1)
            }
            context.stroke(path(for: tables.red, size: size), with: .color(.red), lineWidth: 2)
            context.stroke(path(for: tables.green, size: size), with: .color(.green), lineWidth: 2)
            context.stroke(path(for: tables.blue, size: size), with: .color(.blue), lineWidth: 2)
        }
    }

    private func path(for values: [Float], size: CGSize) -> Path {
        var p = Path()
        guard values.count > 1 else { return p }
        for (idx, val) in values.enumerated() {
            let x = (Double(idx) / Double(values.count - 1)) * size.width
            let y = size.height - (Double(val) * (size.height - 16.0)) - 8.0
            if idx == 0 { p.move(to: CGPoint(x: x, y: y)) } else { p.addLine(to: CGPoint(x: x, y: y)) }
        }
        return p
    }
}
