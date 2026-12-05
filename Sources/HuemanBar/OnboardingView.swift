import AppKit
import HuemanBarKit
import SwiftUI

struct OnboardingSheetView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: Space.lg) {
            HStack(spacing: Space.md) {
                ZStack {
                    RoundedRectangle(cornerRadius: HuemanRadius.lg, style: .continuous)
                        .fill(HuemanSemantic.selectionMutedFill)
                        .frame(width: 56, height: 56)
                    Image(systemName: "sun.and.horizon.fill")
                        .font(.title)
                        .foregroundStyle(Palette.accentText)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Welcome to Hueman")
                        .font(HuemanTypography.heroTitle)
                    Text("Screens run long. Eyes shouldn’t have to.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Text("Step \(model.onboardingStep + 1) of 3")
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, Space.sm)
                    .padding(.vertical, 4)
                    .background(HuemanSemantic.selectionFill, in: Capsule())
                    .foregroundStyle(Palette.accentText)
            }

            Divider()

            Group {
                switch model.onboardingStep {
                case 0:
                    OnboardingStepOneDayCycle()
                case 1:
                    OnboardingStepTwoCurve()
                default:
                    OnboardingStepThreeSystemSetup()
                }
            }
            .frame(maxWidth: .infinity, minHeight: 296, alignment: .topLeading)

            Divider()

            HStack {
                Button("Skip Setup") {
                    model.completeOnboarding()
                }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)

                Spacer()

                if model.onboardingStep > 0 {
                    Button("Back") {
                        model.onboardingStep -= 1
                    }
                }

                if model.onboardingStep < 2 {
                    Button("Continue") {
                        model.onboardingStep += 1
                    }
                    .buttonStyle(.borderedProminent)
                } else {
                    Button("Finish & Follow Your Day") {
                        model.selectMode(.automatic)
                        model.completeOnboarding()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
        }
        .padding(Space.xl)
        .frame(width: 680)
        .gridArea("onboarding")
    }
}

private struct OnboardingStepOneDayCycle: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: Space.md) {
            Text("1. Set your day")
                .font(.headline)

            Text("Hueman softens harsh screen light along the hours you choose — day, wind-down, then sleep — so long stretches feel easier on your eyes. Optional sun times use your time zone only; nothing is sent anywhere.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            DayArcPreview(activePhase: .windDown)
                .frame(height: 72)
                .gridProbe("onboarding-day-arc", area: "onboarding")

            Toggle("Use approximate sun times for this time zone", isOn: Binding(
                get: { model.useSolarSchedule },
                set: { on in
                    model.useSolarSchedule = on
                    if on { model.applySolarScheduleIfNeeded() }
                    model.saveAndApply()
                }
            ))

            Grid(alignment: .leading, horizontalSpacing: Space.lg, verticalSpacing: Space.md) {
                cycleRow("Day starts", symbol: "sun.max.fill", value: $model.dayStartHour, range: 4...11)
                cycleRow("Wind-down", symbol: "moon.stars.fill", value: $model.nightStartHour, range: 16...22)
                cycleRow("Sleep", symbol: "bed.double.fill", value: $model.sleepStartHour, range: 20...23.5)
            }

            HStack(spacing: Space.sm) {
                Image(systemName: "circle.lefthalf.filled")
                    .foregroundStyle(Palette.accentText)
                Text("Preview: at wind-down the screen moves warmer automatically in Automatic mode.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(Space.sm)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(HuemanSemantic.selectionMutedFill, in: RoundedRectangle(cornerRadius: HuemanRadius.sm, style: .continuous))
        }
    }

    private func cycleRow(_ title: String, symbol: String, value: Binding<Double>, range: ClosedRange<Double>) -> some View {
        GridRow {
            Label(title, systemImage: symbol)
                .frame(width: 140, alignment: .leading)
            Slider(value: value, in: range, step: 0.5)
                .onChange(of: value.wrappedValue) { _, _ in
                    model.useSolarSchedule = false
                    model.saveAndApply()
                }
            Text(hourLabel(value.wrappedValue))
                .font(.subheadline.monospacedDigit())
                .frame(width: 72, alignment: .trailing)
        }
    }

    private func hourLabel(_ hour: Double) -> String {
        let h = Int(hour)
        let m = Int((hour - Double(h)) * 60)
        return String(format: "%d:%02d", h, m)
    }
}

private struct OnboardingStepTwoCurve: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(alignment: .leading, spacing: Space.md) {
            Text("2. How far should the look move?")
                .font(.headline)

            Text("Pick a stronger or softer curve. You can change presets anytime from the homepage.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack(spacing: Space.md) {
                ForEach(ProtectionTier.allCases) { tier in
                    let isSelected = model.tier == tier
                    Button {
                        model.selectTier(tier)
                    } label: {
                        VStack(alignment: .leading, spacing: Space.xs) {
                            HStack {
                                Image(systemName: tier == .pro ? "sparkles" : "circle.lefthalf.filled")
                                    .foregroundStyle(Palette.accentText)
                                Text(tier.title)
                                    .font(.headline)
                                Spacer()
                                if isSelected {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(HuemanSemantic.selectionStroke)
                                }
                            }
                            Text(tier == .pro
                                 ? "Stronger evening warmth: 5000K Day · 3400K Wind-down · 2700K Sleep"
                                 : "Softer everyday curve: 6000K Day · 4400K Wind-down · 3700K Sleep")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(Space.md)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            isSelected ? HuemanSemantic.selectionFill : HuemanSemantic.selectionMutedFill,
                            in: RoundedRectangle(cornerRadius: HuemanRadius.md, style: .continuous)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: HuemanRadius.md, style: .continuous)
                                .strokeBorder(isSelected ? HuemanSemantic.selectionStroke : .clear, lineWidth: 2)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }

            Text("Starting preset")
                .font(.subheadline.weight(.semibold))

            HStack(spacing: Space.sm) {
                ForEach([FilterPresetType.health, .sleep, .reading, .programming]) { preset in
                    let selected = model.preset == preset
                    Button {
                        model.selectPreset(preset)
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Image(systemName: preset.symbolName)
                                .foregroundStyle(Palette.accentText)
                            Text(preset.title)
                                .font(.caption.weight(.bold))
                        }
                        .padding(Space.sm)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            selected ? HuemanSemantic.selectionFill : HuemanSemantic.selectionMutedFill,
                            in: RoundedRectangle(cornerRadius: HuemanRadius.sm, style: .continuous)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: HuemanRadius.sm, style: .continuous)
                                .strokeBorder(selected ? HuemanSemantic.selectionStroke : .clear, lineWidth: 2)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

private struct OnboardingStepThreeSystemSetup: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: Space.md) {
            Text("3. Desk habits")
                .font(.headline)

            Toggle("Launch Hueman at login", isOn: Binding(
                get: { model.launchAtLoginEnabled },
                set: { model.setLaunchAtLogin($0) }
            ))

            Toggle("Show live Kelvin & brightness in the menu bar", isOn: $model.showMenuBarText)
                .onChange(of: model.showMenuBarText) { _, _ in model.saveAndApply() }

            Toggle("20-20-20 look-away reminder", isOn: $model.restTimerEnabled)
                .onChange(of: model.restTimerEnabled) { _, _ in model.saveAndApply() }

            Toggle("Quiet sound cues", isOn: $model.soundCuesEnabled)
                .onChange(of: model.soundCuesEnabled) { _, _ in model.saveAndApply() }

            VStack(alignment: .leading, spacing: Space.xs) {
                Text("Shortcuts")
                    .font(.subheadline.weight(.semibold))
                Text("⌃⌥⌘P pause · ⌃⌥⌘M next preset · ⌃⌥⌘←/→ warmer/cooler · ⌃⌥⌘↑/↓ brighter/dimmer")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(Space.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(HuemanSemantic.selectionMutedFill, in: RoundedRectangle(cornerRadius: HuemanRadius.md, style: .continuous))
        }
    }
}

/// Brand day-arc preview: cool track + Desert Sand on the active phase only.
private struct DayArcPreview: View {
    enum Phase { case day, windDown, sleep }

    var activePhase: Phase = .windDown

    var body: some View {
        VStack(alignment: .leading, spacing: Space.xs) {
            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height
                Canvas { context, size in
                    var track = Path()
                    track.move(to: CGPoint(x: w * 0.08, y: h * 0.78))
                    track.addQuadCurve(
                        to: CGPoint(x: w * 0.92, y: h * 0.78),
                        control: CGPoint(x: w * 0.5, y: h * 0.08)
                    )
                    context.stroke(
                        track,
                        with: .color(.secondary.opacity(0.35)),
                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                    )

                    var warm = Path()
                    switch activePhase {
                    case .day:
                        warm.move(to: CGPoint(x: w * 0.08, y: h * 0.78))
                        warm.addQuadCurve(
                            to: CGPoint(x: w * 0.38, y: h * 0.28),
                            control: CGPoint(x: w * 0.2, y: h * 0.35)
                        )
                    case .windDown:
                        warm.move(to: CGPoint(x: w * 0.38, y: h * 0.28))
                        warm.addQuadCurve(
                            to: CGPoint(x: w * 0.68, y: h * 0.32),
                            control: CGPoint(x: w * 0.52, y: h * 0.05)
                        )
                    case .sleep:
                        warm.move(to: CGPoint(x: w * 0.62, y: h * 0.35))
                        warm.addQuadCurve(
                            to: CGPoint(x: w * 0.92, y: h * 0.78),
                            control: CGPoint(x: w * 0.82, y: h * 0.4)
                        )
                    }
                    context.stroke(
                        warm,
                        with: .color(Palette.accent),
                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                    )

                    let dots: [(CGPoint, Bool)] = [
                        (CGPoint(x: w * 0.12, y: h * 0.72), activePhase == .day),
                        (CGPoint(x: w * 0.5, y: h * 0.18), activePhase == .windDown),
                        (CGPoint(x: w * 0.88, y: h * 0.72), activePhase == .sleep),
                    ]
                    for (pt, active) in dots {
                        let r: CGFloat = active ? 5 : 3.5
                        let rect = CGRect(x: pt.x - r, y: pt.y - r, width: r * 2, height: r * 2)
                        context.fill(
                            Path(ellipseIn: rect),
                            with: .color(active ? Palette.accent : Color.secondary.opacity(0.45))
                        )
                    }
                }
            }
            .frame(maxWidth: .infinity)

            HStack {
                Text("Day").font(.caption2).foregroundStyle(activePhase == .day ? Palette.accentText : .secondary)
                Spacer()
                Text("Wind-down").font(.caption2).foregroundStyle(activePhase == .windDown ? Palette.accentText : .secondary)
                Spacer()
                Text("Sleep").font(.caption2).foregroundStyle(activePhase == .sleep ? Palette.accentText : .secondary)
            }
        }
        .padding(Space.sm)
        .background(HuemanSemantic.selectionMutedFill, in: RoundedRectangle(cornerRadius: HuemanRadius.md, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Day arc preview. Active phase: \(label(for: activePhase)).")
    }

    private func label(for phase: Phase) -> String {
        switch phase {
        case .day: "Day"
        case .windDown: "Wind-down"
        case .sleep: "Sleep"
        }
    }
}
