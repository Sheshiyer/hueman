import AppKit
import HuemanBarKit
import SwiftUI

struct OnboardingSheetView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var preview = CircadianPhase.night

    static let steps = ["Your hours", "Your light", "Review"]

    private var finishLabel: String {
        model.hasCompletedOnboarding ? "Save Changes" : "Start Automatic"
    }

    var body: some View {
        @Bindable var model = model
        let step = model.onboardingStep
        let draft = model.welcome
        let spec = model.specification(for: draft.preset, tier: draft.tier)
        VStack(alignment: .leading, spacing: Space.lg) {
            HStack(spacing: Space.md) {
                Image(nsImage: NSApp.applicationIconImage)
                    .resizable().frame(width: 48, height: 48)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Space.xs) {
                    Text("Hueman").font(HuemanTypography.heroTitle)
                    Text("Screens run long. Eyes shouldn’t have to.").foregroundStyle(.secondary)
                }
                Spacer()
                Text("\(Self.steps[step])  ·  \(step + 1) of \(Self.steps.count)")
                    .font(.subheadline.weight(.medium)).foregroundStyle(.secondary)
            }
            .gridProbe("welcome-header", area: "onboarding")

            ScrollView {
                VStack(alignment: .leading, spacing: Space.lg) {
                    Text(["The desk stays on. The light should change.", "How warm should your evening get?", "Your day with Hueman"][step])
                        .font(.title3.bold())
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
                        Text("\(draft.preset.title) · \(draft.tier.title) · \(model.hasCompletedOnboarding ? model.mode.title : "Automatic")")
                            .font(.headline)
                        Toggle("Launch Hueman at login", isOn: $model.welcome.launchAtLogin)
                        Toggle("Show warmth and brightness in the menu bar", isOn: $model.welcome.menuText)
                        Toggle("Remind me to look away for \(model.restBreakSeconds) seconds every \(model.restWorkMinutes) minutes", isOn: $model.welcome.reminders)
                        Toggle("Play quiet sound cues", isOn: $model.welcome.sounds)
                        Label("Pause or resume with ⌃⌥⌘P. Replay this welcome in Settings.", systemImage: "command")
                            .font(.callout).foregroundStyle(.secondary)
                    }
                    if let error = model.welcomeError {
                        Label(error, systemImage: "exclamationmark.triangle")
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 340, alignment: .topLeading)
                .padding(.horizontal, Space.xs)
                .id(step)
            }
            .fitsContent(max: 420)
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
            .gridProbe("welcome-actions", area: "onboarding")
        }
        .animation(reduceMotion ? nil : .default, value: preview)
        .padding(Space.margin)
        .frame(width: 640)
        .tint(Palette.accent)
        .gridArea("onboarding")
        .interactiveDismissDisabled()
        .noInitialFocus()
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
            Text("Set when each change starts. Hueman eases into the new light over \(Int(draft.hours.transitionDurationMinutes)) minutes.")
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
            .accessibilityValue(hourLabel(value.wrappedValue))
            Text(hourLabel(value.wrappedValue)).monospacedDigit()
        }
    }
}

private func hourLabel(_ hour: Double) -> String {
    String(format: "%02d:%02d", Int(hour), Int(hour * 60) % 60)
}

/// One continuous path keeps the highlighted segment and dots on the same arc.
private struct DayArcPreview: View {
    let schedule: CircadianScheduleConfig
    let spec: PresetSpecification
    @Binding var phase: CircadianPhase

    var body: some View {
        let phases: [CircadianPhase] = schedule.useSleepPhase ? [.day, .night, .sleep] : [.day, .night]
        let selected = phases.firstIndex(of: phase) ?? 1
        let hours = [schedule.dayStartHour, schedule.nightStartHour, schedule.sleepStartHour]
        VStack(spacing: Space.sm) {
            Canvas { context, size in
                let w = size.width
                let h = size.height
                let count = CGFloat(phases.count)
                var arc = Path()
                arc.move(to: CGPoint(x: 0, y: h - 4))
                arc.addQuadCurve(to: CGPoint(x: w, y: h - 4), control: CGPoint(x: w / 2, y: 20 - h))
                let stroke = StrokeStyle(lineWidth: 4, lineCap: .round)
                context.stroke(arc, with: .color(.secondary.opacity(0.35)), style: stroke)
                let start = CGFloat(selected) / count
                let segment = arc.trimmedPath(from: start, to: start + 1 / count)
                context.stroke(segment, with: .color(Palette.accent), style: stroke)
                for index in phases.indices {
                    let t = (CGFloat(index) + 0.5) / count
                    let y = h - 4 + 2 * t * (1 - t) * (24 - 2 * h)
                    let radius: CGFloat = selected == index ? 6 : 4
                    let dot = CGRect(x: w * t - radius, y: y - radius, width: 2 * radius, height: 2 * radius)
                    context.fill(Path(ellipseIn: dot), with: .color(selected == index ? Palette.accent : .secondary))
                }
            }
            .frame(height: 48)
            .accessibilityHidden(true)
            HStack(spacing: Space.sm) {
                ForEach(Array(phases.enumerated()), id: \.element) { index, item in
                    let target = spec.target(for: item)
                    Button {
                        phase = item
                    } label: {
                        VStack(spacing: Space.xs) {
                            Label("\(item.title) · \(hourLabel(hours[index]))", systemImage: item.symbolName)
                                .font(.headline)
                            Text("\(target.kelvin) K · \(target.brightnessPercent)%")
                                .monospacedDigit().foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Space.sm)
                        .background(index == selected ? HuemanSemantic.selectionFill : HuemanSemantic.selectionMutedFill,
                                    in: RoundedRectangle(cornerRadius: HuemanRadius.sm))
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
