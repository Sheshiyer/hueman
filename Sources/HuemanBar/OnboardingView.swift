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
                    RoundedRectangle(cornerRadius: LumenRadius.lg, style: .continuous)
                        .fill(LumenSemantic.selectionMutedFill)
                        .frame(width: 56, height: 56)
                    Image(systemName: "sun.and.horizon.fill")
                        .font(.title)
                        .foregroundStyle(Palette.accentText)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Welcome to Hueman Bar")
                        .font(LumenTypography.heroTitle)
                    Text("Your day has colours. Your screen forgot.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Text("Step \(model.onboardingStep + 1) of 3")
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, Space.sm)
                    .padding(.vertical, 4)
                    .background(LumenSemantic.selectionFill, in: Capsule())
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

            Text("Hueman Bar shifts screen warmth along the hours you choose — day, wind-down, then sleep. Optional sun times use your time zone only; nothing is sent anywhere.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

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
            .background(LumenSemantic.selectionMutedFill, in: RoundedRectangle(cornerRadius: LumenRadius.sm, style: .continuous))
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
                                        .foregroundStyle(LumenSemantic.selectionStroke)
                                }
                            }
                            Text(tier == .pro
                                 ? "Stronger evening warmth: 5000K Day · 3400K Night · 2700K Sleep"
                                 : "Softer everyday curve: 6000K Day · 4400K Night · 3700K Sleep")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(Space.md)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            isSelected ? LumenSemantic.selectionFill : LumenSemantic.selectionMutedFill,
                            in: RoundedRectangle(cornerRadius: LumenRadius.md, style: .continuous)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: LumenRadius.md, style: .continuous)
                                .strokeBorder(isSelected ? LumenSemantic.selectionStroke : .clear, lineWidth: 2)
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
                            selected ? LumenSemantic.selectionFill : LumenSemantic.selectionMutedFill,
                            in: RoundedRectangle(cornerRadius: LumenRadius.sm, style: .continuous)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: LumenRadius.sm, style: .continuous)
                                .strokeBorder(selected ? LumenSemantic.selectionStroke : .clear, lineWidth: 2)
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

            Toggle("Launch Hueman Bar at login", isOn: Binding(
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
            .background(LumenSemantic.selectionMutedFill, in: RoundedRectangle(cornerRadius: LumenRadius.md, style: .continuous))
        }
    }
}
