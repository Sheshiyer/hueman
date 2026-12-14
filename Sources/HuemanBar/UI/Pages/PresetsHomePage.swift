import HuemanBarKit
import SwiftUI

struct PresetsHomePage: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        @Bindable var model = model
        let state = model.effectiveState
        VStack(alignment: .leading, spacing: Space.xxl) {
            VStack(spacing: 0) {
                LightScene()
                    .frame(height: 196)
                    .animation(reduceMotion ? nil : .default, value: state.phase)
                LightSliders()
                    .padding(.horizontal, Space.xxl)
                    .padding(.vertical, Space.xl)
            }
            .background(HuemanSemantic.panel)
            .clipShape(RoundedRectangle(cornerRadius: HuemanRadius.scene))
            .overlay(RoundedRectangle(cornerRadius: HuemanRadius.scene).strokeBorder(HuemanSemantic.cardStroke))
            .shadow(color: HuemanSemantic.shade, radius: Space.sm, y: Space.xs)
            .gridProbe("current-light", area: SidebarItem.presets.rawValue)

            VStack(alignment: .leading, spacing: Space.lg) {
                HStack(spacing: Space.md) {
                    Text("Presets").font(HuemanTypography.heroTitle)
                    Spacer()
                    Text("Warmth").font(.callout).foregroundStyle(.secondary)
                    Picker("Warmth", selection: Binding(get: { model.tier }, set: { model.selectTier($0) })) {
                        ForEach(ProtectionTier.allCases) { tier in Text(tier.title).tag(tier) }
                    }
                    .labelsHidden().pickerStyle(.segmented)
                    .frame(width: 152)
                    .help("Max adds deeper warmth. Gentle keeps the change smaller.")
                }

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 224), spacing: Space.md)], spacing: Space.md) {
                    ForEach(FilterPresetType.allCases) { preset in
                        PresetChoice(preset: preset, spec: model.specification(for: preset, tier: model.tier),
                                     selected: model.preset == preset, phase: state.phase,
                                     recommended: model.recommendedPreset(for: state.phase) == preset) {
                            model.selectPreset(preset)
                        }
                    }
                }
            }
            .gridProbe("presets-grid", area: SidebarItem.presets.rawValue)

            DisclosureGroup("Check the effect on your display", isExpanded: $model.presetsVerifyExpanded) {
                PresetsVerifyStrip().padding(.top, Space.sm)
            }
            .font(.headline)
            .gridProbe("verify-strip", area: SidebarItem.presets.rawValue)
        }
    }
}

private struct LightScene: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let state = model.effectiveState
        ZStack(alignment: .leading) {
            DayLandscape(phase: state.phase)
                .saturation(state.isEffectivelyPaused ? 0.1 : 1)
            VStack(alignment: .leading, spacing: Space.sm) {
                HStack(spacing: Space.sm) {
                    Image(systemName: state.isEffectivelyPaused ? "pause.fill" : state.phase.symbolName)
                    Text((model.mode == .manual ? "Manual" : state.preset.title).uppercased())
                        .tracking(1.4)
                    if model.isPreviewingHour {
                        Text("PREVIEW").tracking(1.4)
                    }
                }
                .font(HuemanTypography.eyebrow)
                .foregroundStyle(.primary.opacity(0.88))
                Text(model.phaseHeading)
                    .font(HuemanTypography.phaseTitle)
                if !state.isEffectivelyPaused {
                    HStack(spacing: Space.md) {
                        Label("\(state.kelvin) K", systemImage: "thermometer.medium")
                        Label("\(state.brightnessPercent)%", systemImage: "sun.max")
                    }
                    .font(.body.weight(.medium).monospacedDigit())
                }
                Spacer(minLength: 0)
                Button { model.sidebar = .schedule } label: {
                    HStack(spacing: Space.sm) {
                        Text(model.scheduleHint)
                        Image(systemName: "chevron.right").font(.caption.bold())
                    }
                    .font(.callout.weight(.medium))
                    .foregroundStyle(.primary.opacity(0.90))
                }
                .buttonStyle(.plain)
                .help("Open Schedule")
            }
            .padding(.horizontal, Space.section)
            .padding(.vertical, Space.xxl)
            .environment(\.colorScheme, .dark)
        }
    }
}

private struct PresetChoice: View {
    let preset: FilterPresetType
    let spec: PresetSpecification
    let selected: Bool
    let phase: CircadianPhase
    let recommended: Bool
    let action: () -> Void
    @State private var hovering = false

    private var detail: String {
        switch preset {
        case .health: "Everyday warmth"
        case .sleep: "Red light only"
        case .reading: "Soft paper tone"
        case .programming: "Inverted colors"
        case .biohacker: "Inverted red"
        case .sunglasses: "Neutral dimming"
        case .dark: "Soft vignette"
        case .movie: "Brighter shadows"
        case .overlay: "Amber tint"
        case .gaming: "Warm contrast"
        case .custom: "Your own curve"
        }
    }

    var body: some View {
        let target = spec.target(for: phase)
        Button(action: action) {
            HStack(spacing: Space.md) {
                Image(systemName: preset.symbolName)
                    .font(.system(size: 19, weight: .medium))
                    .foregroundStyle(selected ? Palette.accentText : Color.primary.opacity(0.8))
                    .frame(width: 40, height: 40)
                    .background(selected ? HuemanSemantic.selectionFill : HuemanSemantic.selectionMutedFill,
                                in: RoundedRectangle(cornerRadius: HuemanRadius.md))
                VStack(alignment: .leading, spacing: Space.xs) {
                    Text(preset.title).font(HuemanTypography.presetName)
                    Text(detail).font(.callout).foregroundStyle(.secondary)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.9)
                Spacer(minLength: 0)
                if selected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title3).foregroundStyle(Palette.accentText)
                } else if recommended {
                    Image(systemName: "sparkles").foregroundStyle(Palette.accentText)
                        .accessibilityLabel("Recommended now")
                }
            }
            .padding(.horizontal, Space.lg)
            .frame(height: 76)
            .background(HuemanSemantic.panel)
            .overlay {
                if selected || hovering {
                    RoundedRectangle(cornerRadius: HuemanRadius.md)
                        .fill(Palette.accent.opacity(selected ? 0.075 : 0.04))
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: HuemanRadius.md))
            .overlay {
                RoundedRectangle(cornerRadius: HuemanRadius.md)
                    .strokeBorder(selected ? Palette.accent : (hovering ? Palette.accent.opacity(0.5) : HuemanSemantic.cardStroke),
                                  lineWidth: selected ? 2 : 1)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .help("\(preset.summary)\n\(phase.title) · \(target.kelvin) K · \(target.brightnessPercent)%")
        .accessibilityLabel("\(preset.title), \(detail)")
        .accessibilityValue("\(target.kelvin) kelvin, \(target.brightnessPercent) percent")
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

private struct PresetsVerifyStrip: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(alignment: .leading, spacing: Space.xs) {
            Text(model.lastTestFeedback)
                .font(.caption)
                .foregroundStyle(.secondary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Space.sm) {
                    ForEach(VisualTestCase.allCases) { tc in
                        let isCurrent = model.activeVisualTest == tc
                        Button {
                            model.runVisualVerification(tc)
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: tc.symbol)
                                Text(tc.title)
                            }
                            .font(.caption.weight(isCurrent ? .bold : .medium))
                            .padding(.horizontal, Space.sm)
                            .padding(.vertical, Space.xs)
                            .background(
                                isCurrent ? HuemanSemantic.selectionFill : HuemanSemantic.selectionMutedFill,
                                in: RoundedRectangle(cornerRadius: HuemanRadius.sm, style: .continuous)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: HuemanRadius.sm, style: .continuous)
                                    .strokeBorder(isCurrent ? HuemanSemantic.selectionStroke : .clear, lineWidth: 2)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(Space.md)
        .background(HuemanSemantic.panel, in: RoundedRectangle(cornerRadius: HuemanRadius.md, style: .continuous))
    }
}
