import AppKit
import HuemanBarKit
import SwiftUI

struct OnboardingSheetView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var preview = CircadianPhase.night

    static let steps = ["Your daily rhythm", "Choose your light", "Review your choices"]

    private var finishLabel: String {
        model.hasCompletedOnboarding ? "Save Changes" : "Start Automatic"
    }

    var body: some View {
        @Bindable var model = model
        let step = model.onboardingStep
        let draft = model.welcome
        let spec = model.specification(for: draft.preset, tier: draft.tier)
        VStack(alignment: .leading, spacing: Space.lg) {
            ZStack(alignment: .leading) {
                DayLandscape(phase: preview)
                VStack(alignment: .leading, spacing: Space.sm) {
                    Text("HUEMAN    /    \(step + 1) OF \(Self.steps.count)")
                        .font(HuemanTypography.eyebrow).tracking(1.2)
                    Text(Self.steps[step])
                        .font(HuemanTypography.heroTitle)
                    HStack(spacing: Space.xs) {
                        ForEach(Self.steps.indices, id: \.self) { i in
                            Capsule().fill(.primary.opacity(i <= step ? 1 : 0.32))
                                .frame(width: 32, height: 4)
                        }
                    }
                    .accessibilityHidden(true)
                }
                .padding(Space.xl)
                .environment(\.colorScheme, .dark)
            }
            .frame(height: 120)
            .clipShape(RoundedRectangle(cornerRadius: HuemanRadius.lg))
            .gridProbe("welcome-header", area: "onboarding")

            ScrollView {
                VStack(alignment: .leading, spacing: Space.lg) {
                    DayArcPreview(schedule: draft.hours, spec: spec, phase: $preview)
                    switch step {
                    case 0:
                        WelcomeHours(draft: $model.welcome)
                    case 1:
                        Picker("Warmth", selection: $model.welcome.tier) {
                            ForEach(ProtectionTier.allCases) { tier in
                                Text(tier.title).tag(tier)
                            }
                        }
                        .pickerStyle(.segmented)
                        Picker("Starting preset", selection: $model.welcome.preset) {
                            ForEach(FilterPresetType.allCases) { preset in
                                Label(preset.title, systemImage: preset.symbolName).tag(preset)
                            }
                        }
                        HStack(spacing: Space.md) {
                            LightSample(spec: spec, phase: preview)
                            VStack(alignment: .leading, spacing: Space.xs) {
                                Text("\(preview.title) preview").font(.headline)
                                Text(draft.preset.summary)
                                    .foregroundStyle(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        Label("Select a phase to preview it here. Your display stays as it is until you save.", systemImage: "display")
                            .font(.callout)
                    default:
                        Text("\(draft.preset.title)  ·  \(draft.tier.title)  ·  \(model.hasCompletedOnboarding ? model.mode.title : "Automatic")")
                            .font(.headline)
                        option("Launch Hueman at login", $model.welcome.launchAtLogin)
                        option("Show temperature and brightness in the menu bar", $model.welcome.menuText)
                        option("Remind me to look away for \(model.restBreakSeconds) seconds every \(model.restWorkMinutes) minutes", $model.welcome.reminders)
                        option("Play quiet sound cues", $model.welcome.sounds)
                        Label("Use ⌃⌥⌘P to pause. Revisit these choices in Settings.", systemImage: "command")
                            .font(.callout).foregroundStyle(.secondary)
                    }
                    if let error = model.welcomeError {
                        Label(error, systemImage: "exclamationmark.triangle")
                    }
                }
                .toggleStyle(.switch)
                .frame(maxWidth: .infinity, minHeight: 284, alignment: .topLeading)
                .padding(.horizontal, Space.xs)
                .id(step)
            }
            .fitsContent(max: 348)
            .gridProbe("welcome-step", area: "onboarding")

            HStack {
                Button(model.hasCompletedOnboarding ? "Cancel" : "Start Paused") {
                    model.completeOnboarding(skip: true)
                }
                .keyboardShortcut(.cancelAction)
                Spacer()
                if step > 0 {
                    Button("Back") { model.onboardingStep -= 1 }
                        .keyboardShortcut("[", modifiers: .command)
                }
                Button(step == Self.steps.count - 1 ? finishLabel : "Continue") {
                    if step < Self.steps.count - 1 {
                        model.onboardingStep += 1
                    } else {
                        model.completeOnboarding()
                    }
                }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.defaultAction)
                .disabled(!draft.hours.hasOrderedPhases)
            }
            .controlSize(.large)
            .gridProbe("welcome-actions", area: "onboarding")
        }
        .animation(reduceMotion ? nil : .default, value: preview)
        .padding(Space.margin)
        .frame(width: 648)
        .tint(Palette.accent)
        .gridArea("onboarding")
        .interactiveDismissDisabled()
        .noInitialFocus()
    }

    private func option(_ label: String, _ enabled: Binding<Bool>) -> some View {
        HStack {
            Text(label).accessibilityHidden(true)
            Spacer()
            Toggle(label, isOn: enabled).labelsHidden()
        }
    }
}

/// Display a sample ramp inside the sheet. Never write a hardware table for a preview.
private struct LightSample: View {
    let spec: PresetSpecification
    let phase: CircadianPhase

    var body: some View {
        let target = spec.target(for: phase)
        let table = GammaRampBuilder.buildTables(kelvin: target.kelvin, brightnessPercent: target.brightnessPercent,
                                                inverted: spec.invertsColors, grayscalePaper: spec.usesGrayscale,
                                                capacity: 6)
        HStack(spacing: 0) {
            ForEach(0..<table.capacity, id: \.self) { i in
                Color(red: Double(table.red[i]), green: Double(table.green[i]), blue: Double(table.blue[i]))
            }
        }
        .frame(width: 112, height: 56)
        .clipShape(RoundedRectangle(cornerRadius: HuemanRadius.sm))
        .accessibilityHidden(true)
    }
}

private struct WelcomeHours: View {
    @Binding var draft: WelcomeDraft

    var body: some View {
        VStack(alignment: .leading, spacing: Space.md) {
            Text("Set your hours. Each transition takes \(Int(draft.hours.transitionDurationMinutes)) minutes.")
                .foregroundStyle(.secondary)
            Grid(alignment: .leading, horizontalSpacing: Space.lg, verticalSpacing: Space.md) {
                row(.day, value: $draft.hours.dayStartHour)
                row(.night, value: $draft.hours.nightStartHour)
                if draft.hours.useSleepPhase {
                    row(.sleep, value: $draft.hours.sleepStartHour)
                }
            }
            HStack(spacing: Space.xl) {
                Toggle("Include sleep", isOn: $draft.hours.useSleepPhase)
                Toggle("Estimate hours from my time zone", isOn: Binding(
                    get: { draft.solar }, set: { draft.useEstimates($0) }
                ))
            }
            if !draft.hours.hasOrderedPhases {
                Label("Start wind-down after Day, then Sleep before the next Day.", systemImage: "exclamationmark.triangle")
            } else {
                Label("Your settings stay on this Mac. Hueman doesn’t ask for your location.", systemImage: "lock")
                    .font(.callout).foregroundStyle(.secondary)
            }
        }
    }

    private func row(_ phase: CircadianPhase, value: Binding<Double>) -> some View {
        GridRow {
            Label(phase.title, systemImage: phase.symbolName)
            Slider(value: Binding(
                get: { value.wrappedValue },
                set: { draft.solar = false; value.wrappedValue = $0 }
            ), in: 0...23.5, step: 0.5)
            .accessibilityLabel(phase.title)
            .accessibilityValue(timeOfDay(value.wrappedValue))
            Text(timeOfDay(value.wrappedValue)).monospacedDigit()
        }
    }
}

private struct DayArcPreview: View {
    let schedule: CircadianScheduleConfig
    let spec: PresetSpecification
    @Binding var phase: CircadianPhase

    var body: some View {
        let phases: [CircadianPhase] = schedule.useSleepPhase ? [.day, .night, .sleep] : [.day, .night]
        let selected = phases.firstIndex(of: phase) ?? 1
        let hours = [schedule.dayStartHour, schedule.nightStartHour, schedule.sleepStartHour]
        VStack(spacing: Space.sm) {
            HStack(spacing: Space.sm) {
                ForEach(Array(phases.enumerated()), id: \.element) { index, item in
                    let target = spec.target(for: item)
                    Button {
                        phase = item
                    } label: {
                        VStack(spacing: Space.xs) {
                            Label("\(item.title) · \(timeOfDay(hours[index]))", systemImage: item.symbolName)
                                .font(.headline)
                            Text("\(target.kelvin) K · \(target.brightnessPercent)%")
                                .monospacedDigit().foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Space.md)
                        .background(index == selected ? HuemanSemantic.selectionFill : HuemanSemantic.selectionMutedFill,
                                    in: RoundedRectangle(cornerRadius: HuemanRadius.md))
                        .overlay {
                            if index == selected {
                                RoundedRectangle(cornerRadius: HuemanRadius.md)
                                    .strokeBorder(Palette.accent, lineWidth: 1)
                            }
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(index == selected ? .isSelected : [])
                }
            }
        }
        .onChange(of: schedule.useSleepPhase) { _, show in
            if !show && phase == .sleep { phase = .night }
        }
    }
}
