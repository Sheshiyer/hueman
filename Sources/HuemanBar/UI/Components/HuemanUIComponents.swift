import HuemanBarKit
import SwiftUI

// MARK: - Surface & sections

struct HuemanSurface<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Space.xl)
            .background(HuemanSemantic.panel, in: RoundedRectangle(cornerRadius: HuemanRadius.md, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: HuemanRadius.md, style: .continuous)
                    .strokeBorder(HuemanSemantic.cardStroke, lineWidth: 1)
            )
    }
}

struct HuemanSectionHeader: View {
    let title: String
    var symbol: String? = nil
    var caption: String? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            if let symbol {
                Label(title, systemImage: symbol)
                    .font(HuemanTypography.sectionTitle)
            } else {
                Text(title)
                    .font(HuemanTypography.sectionTitle)
            }
            Spacer()
            if let caption {
                Text(caption)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.trailing)
            }
        }
    }
}


struct HuemanStatusRow: View {
    let state: EffectiveDisplayState

    var body: some View {
        HStack(spacing: Space.md) {
            Label(state.preset.title, systemImage: state.preset.symbolName)
            Text(state.isEffectivelyPaused ? "Paused" : state.phase.title)
                .foregroundStyle(.secondary)
            if !state.isEffectivelyPaused {
                Text("\(state.kelvin) K").foregroundStyle(Palette.accentText)
                Text("\(state.brightnessPercent)%")
            }
        }
        .font(.body.weight(.medium).monospacedDigit())
    }
}

struct LightModePicker: View {
    @Environment(AppModel.self) private var model
    var body: some View {
        Picker("Mode", selection: Binding(get: { model.mode }, set: { model.selectMode($0) })) {
            Text("Automatic").tag(AutomationMode.automatic)
            Text("Manual").tag(AutomationMode.manual)
        }
        .pickerStyle(.segmented)
        .labelsHidden()
        .help("Follow your schedule or keep the light fixed")
    }
}

struct PauseControl: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let paused = model.mode == .paused
        Menu {
            Button("Pause for 15 minutes") { model.scheduleTimedPause(minutes: 15) }
            Button("Pause for 1 hour") { model.scheduleTimedPause(minutes: 60) }
            Button("Until tomorrow at \(timeOfDay(model.dayStartHour))") { model.scheduleTimedPauseUntilTomorrow() }
            if model.timedPauseResumeAt != nil {
                Divider()
                Button("Cancel timed pause") { model.cancelTimedPause() }
            }
        } label: {
            Label(paused ? "Resume" : "Pause", systemImage: paused ? "play.fill" : "pause.fill")
                .labelStyle(.titleAndIcon)
        } primaryAction: {
            model.togglePause()
        }
        .help(paused ? "Resume the previous mode" : "Pause or choose a duration")
    }
}

func timeOfDay(_ hour: Double) -> String {
    let minutes = Int((hour * 60).rounded()) % (24 * 60)
    return String(format: "%02d:%02d", minutes / 60, minutes % 60)
}

extension AppModel {
    var breakTimeLabel: String {
        String(format: "%02d:%02d", remainingWorkSeconds / 60, remainingWorkSeconds % 60)
    }

    var phaseHeading: String {
        if effectiveState.isEffectivelyPaused { return "Paused" }
        if mode == .manual { return preset.title }
        return effectiveState.phase.title
    }

    var scheduleHint: String {
        if let app = pausingAppName { return "Paused while \(app) is active" }
        if let date = timedPauseResumeAt {
            return "Resumes at " + date.formatted(date: .omitted, time: .shortened)
        }
        if mode == .paused { return "Using your display’s original colors" }
        if mode == .manual { return "Fixed light until you switch to Automatic" }
        switch effectiveState.phase {
        case .day: return "Wind-down starts at \(timeOfDay(nightStartHour))"
        case .night where useSleepPhase: return "Sleep starts at \(timeOfDay(sleepStartHour))"
        default: return "Day starts at \(timeOfDay(dayStartHour))"
        }
    }
}

struct BreakRing: View {
    @Environment(AppModel.self) private var model
    let diameter: CGFloat

    var body: some View {
        let duration = model.isOnBreakReminder ? model.restBreakSeconds : model.restWorkMinutes * 60
        let progress = min(1, max(0, Double(model.remainingWorkSeconds) / Double(max(duration, 1))))
        ZStack {
            Circle().stroke(HuemanSemantic.cardStroke, lineWidth: diameter / 14)
            Circle().trim(from: 0, to: progress)
                .stroke(Palette.accent, style: StrokeStyle(lineWidth: diameter / 14, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Image(systemName: "eye").font(.system(size: diameter * 0.42))
        }
        .frame(width: diameter, height: diameter)
        .accessibilityHidden(true)
    }
}

struct LightSliders: View {
    @Environment(AppModel.self) private var model
    var compact = false

    var body: some View {
        let layout = compact ? AnyLayout(VStackLayout(spacing: Space.md)) : AnyLayout(HStackLayout(spacing: Space.section))
        let shown = model.effectiveState
        layout {
            adjustment("Temperature", icon: "thermometer.medium", value: "\(shown.kelvin.formatted()) K",
                       range: 0...10000, step: 100, color: HuemanSemantic.kelvinWarm,
                       binding: Binding(get: { Double(model.effectiveState.kelvin) },
                                        set: { model.adjustLight(kelvin: Int($0.rounded())) }))
            adjustment("Brightness", icon: "sun.max", value: "\(shown.brightnessPercent)%",
                       range: 10...120, step: 5, color: HuemanSemantic.kelvinCool,
                       binding: Binding(get: { Double(model.effectiveState.brightnessPercent) },
                                        set: { model.adjustLight(brightness: Int($0.rounded())) }))
        }
        .disabled(shown.isEffectivelyPaused)
    }

    private func adjustment(_ title: String, icon: String, value: String, range: ClosedRange<Double>, step: Double,
                            color: Color, binding: Binding<Double>) -> some View {
        VStack(spacing: Space.sm) {
            HStack {
                Image(systemName: icon).foregroundStyle(color).frame(width: 16)
                Text(title).font(.body.weight(.medium))
                Spacer()
                Text(model.effectiveState.isEffectivelyPaused ? "—" : value)
                    .font(.body.weight(.semibold).monospacedDigit())
            }
            Slider(value: binding, in: range, step: step)
                .tint(color)
                .accessibilityLabel(title)
                .accessibilityValue(value)
                .help("Changing \(title.lowercased()) switches to Manual")
        }
        .frame(maxWidth: .infinity)
    }
}
