import HuemanBarKit
import SwiftUI

struct OverlayAndEffectsPage: View {
    @Environment(AppModel.self) private var model

    private let swatchColumns = Array(repeating: GridItem(.flexible(), spacing: Space.md), count: 6)

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: Space.lg) {
            HuemanSurface {
                VStack(alignment: .leading, spacing: Space.md) {
                    HStack {
                        Text("Color overlay").font(HuemanTypography.heroTitle)
                        Spacer()
                        Toggle("Use on all presets", isOn: $model.forceOverlayOnAllModes)
                            .toggleStyle(.switch)
                            .onChange(of: model.forceOverlayOnAllModes) { _, _ in model.saveAndApply() }
                    }

                    if !model.forceOverlayOnAllModes {
                        Text(model.preset == .overlay
                             ? "Overlay uses scheduled intensity. Turn on “Use on all presets” to set it yourself."
                             : "Choose the Overlay preset to use this tint, or turn it on for all presets.")
                            .foregroundStyle(.secondary).font(.callout)
                    }
                    LazyVGrid(columns: swatchColumns, spacing: Space.md) {
                        ForEach(OverlayPigment.allCases) { pigment in
                            pigmentSwatch(pigment)
                        }
                    }

                    HStack(spacing: Space.xl) {
                        sliderBlock("Tint strength", value: $model.overlayOpacityPercent, range: 0...80)
                        sliderBlock("Dimming", value: $model.overlayDimPercent, range: 0...70)
                    }
                    .disabled(!model.forceOverlayOnAllModes)
                }
            }
            .gridProbe("overlay-pigments", area: SidebarItem.effects.rawValue)

            HuemanSurface {
                VStack(alignment: .leading, spacing: Space.md) {
                    HuemanSectionHeader(title: "Spotlight", caption: "Applies to the Dark preset")

                    HStack(spacing: Space.xl) {
                        sliderBlock("Edge darkness", value: $model.vignetteOpacityPercent, range: 10...85)
                        sliderBlock("Radius", value: $model.vignetteRadiusPercent, range: 15...75)
                    }

                    Divider()
                    HuemanSectionHeader(title: "Color adjustments")
                    VStack(alignment: .leading, spacing: Space.xs) {
                        HStack {
                            Text("Gamma")
                            Spacer()
                            Text(String(format: "%.2f", model.gammaFixer)).monospacedDigit()
                        }
                        .font(.subheadline)
                        Slider(value: $model.gammaFixer, in: 0.6...1.8, step: 0.05)
                            .accessibilityLabel("Gamma")
                            .onChange(of: model.gammaFixer) { _, _ in model.saveAndApply() }
                    }

                    HStack(spacing: Space.xl) {
                        Toggle("Invert colors", isOn: $model.overrideInvertColors)
                            .onChange(of: model.overrideInvertColors) { _, _ in model.saveAndApply() }
                        Toggle("Grayscale", isOn: $model.overrideGrayscale)
                            .onChange(of: model.overrideGrayscale) { _, _ in model.saveAndApply() }
                    }
                    .toggleStyle(.switch)
                }
            }
            .gridProbe("vignette-effects", area: SidebarItem.effects.rawValue)
        }
    }

    private func pigmentSwatch(_ pigment: OverlayPigment) -> some View {
        let rgb = pigment.baseRGB255
        let selected = model.overlayPigment == pigment
        return Button {
            model.overlayPigment = pigment
            model.saveAndApply()
        } label: {
            let color = Color(red: Double(rgb.r) / 255, green: Double(rgb.g) / 255, blue: Double(rgb.b) / 255)
            VStack(spacing: Space.sm) {
                RoundedRectangle(cornerRadius: HuemanRadius.sm)
                    .fill(color.gradient)
                    .frame(height: 48)
                    .overlay(RoundedRectangle(cornerRadius: HuemanRadius.sm).strokeBorder(HuemanSemantic.cardStroke))
                    .overlay {
                        if selected {
                            Image(systemName: "checkmark.circle.fill")
                                .symbolRenderingMode(.palette).foregroundStyle(.white, .black.opacity(0.72))
                                .font(.title2)
                        }
                    }
                Text(pigment.title).font(.callout.weight(selected ? .semibold : .regular))
                    .lineLimit(1).minimumScaleFactor(0.85)
            }
            .padding(Space.xs)
            .padding(.bottom, Space.xs)
            .background(selected ? HuemanSemantic.selectionFill : .clear,
                        in: RoundedRectangle(cornerRadius: HuemanRadius.md))
            .overlay(RoundedRectangle(cornerRadius: HuemanRadius.md)
                .strokeBorder(selected ? HuemanSemantic.selectionStroke : .clear, lineWidth: 2))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(pigment.title)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func sliderBlock(_ title: String, value: Binding<Int>, range: ClosedRange<Int>) -> some View {
        VStack(alignment: .leading, spacing: Space.xs) {
            HStack {
                Text(title)
                Spacer()
                Text("\(value.wrappedValue)%").monospacedDigit()
            }
            .font(.subheadline)
            Slider(value: Binding(get: { Double(value.wrappedValue) }, set: { value.wrappedValue = Int($0); model.saveAndApply() }), in: Double(range.lowerBound)...Double(range.upperBound), step: 5)
                .accessibilityLabel(title)
                .accessibilityValue("\(value.wrappedValue)%")
        }
    }
}
