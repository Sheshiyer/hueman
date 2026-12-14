import HuemanBarKit
import SwiftUI

struct LightAndSchedulePage: View {
    @Environment(AppModel.self) private var model
    @State private var pending: CircadianScheduleConfig?

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: Space.lg) {
            HuemanSurface {
                VStack(alignment: .leading, spacing: Space.md) {
                    HStack(alignment: .center, spacing: Space.lg) {
                        VStack(alignment: .leading, spacing: Space.xs) {
                            Text("Your day in light").font(HuemanTypography.heroTitle)
                            Text("\(model.preset.title)  ·  \(model.tier.title)  ·  \(model.circadianEvaluation.phase.title) at \(timeOfDay(model.currentHourOfDay))")
                                .font(.callout.monospacedDigit()).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Toggle(model.mode == .automatic ? "Preview on display" : "Preview curve",
                               isOn: $model.isPreviewingHour)
                            .toggleStyle(.switch)
                            .onChange(of: model.isPreviewingHour) { _, _ in model.applyCurrentDisplayState() }
                    }
                    HStack(spacing: Space.xl) {
                        Label("\(model.circadianEvaluation.kelvin) K", systemImage: "thermometer.medium")
                            .foregroundStyle(HuemanSemantic.chartKelvin)
                        Label("\(model.circadianEvaluation.brightnessPercent)%", systemImage: "sun.max")
                            .foregroundStyle(HuemanSemantic.kelvinCool)
                    }
                    .font(.headline.monospacedDigit())

                    CircadianCurveChart(
                        spec: model.activeSpecification,
                        schedule: model.scheduleConfig,
                        activeHour: model.currentHourOfDay
                    )
                    .frame(height: 148)

                    if model.isPreviewingHour {
                        HStack(spacing: Space.md) {
                            Text("Preview at \(timeOfDay(model.previewHourOfDay))")
                                .font(.subheadline.weight(.semibold).monospacedDigit())
                                .frame(width: 148, alignment: .leading)
                            Slider(value: $model.previewHourOfDay, in: 0...23.75, step: 0.25)
                                .onChange(of: model.previewHourOfDay) { _, _ in
                                    model.applyCurrentDisplayState()
                                }
                        }
                    }
                }
            }
            .onDisappear {
                if model.isPreviewingHour {
                    model.isPreviewingHour = false
                    model.applyCurrentDisplayState()
                }
            }
            .gridProbe("circadian-chart", area: SidebarItem.schedule.rawValue)

            HuemanSurface {
                VStack(alignment: .leading, spacing: Space.md) {
                    HStack {
                        HuemanSectionHeader(title: "Your hours")
                        Toggle("Estimate from time zone", isOn: Binding(
                            get: { model.useSolarSchedule },
                            set: {
                                pending = nil
                                model.useSolarSchedule = $0
                                model.applySolarScheduleIfNeeded()
                                model.saveAndApply()
                            }
                        ))
                        .toggleStyle(.switch)
                        .fixedSize()
                        .help("Estimate sunrise and sunset without asking for your location")
                    }

                    Grid(alignment: .leading, horizontalSpacing: Space.lg, verticalSpacing: Space.md) {
                        scheduleRow("Day starts", symbol: "sun.max.fill", key: \.dayStartHour)
                        scheduleRow("Wind-down", symbol: "moon.stars.fill", key: \.nightStartHour)
                        if (pending ?? model.scheduleConfig).useSleepPhase {
                            scheduleRow("Sleep starts", symbol: "bed.double.fill", key: \.sleepStartHour)
                        }
                        GridRow {
                            Label("Transition", systemImage: "timelapse")
                                .frame(width: 160, alignment: .leading)
                            Slider(value: $model.transitionMinutes, in: 10...180, step: 10)
                                .onChange(of: model.transitionMinutes) { _, _ in model.saveAndApply() }
                            Text("\(Int(model.transitionMinutes)) min")
                                .font(.subheadline.monospacedDigit())
                                .frame(width: 64, alignment: .trailing)
                        }
                    }

                    Toggle("Include sleep", isOn: scheduleField(\.useSleepPhase)).toggleStyle(.switch)
                    if pending != nil || !model.scheduleConfig.hasOrderedPhases {
                        Label("Choose distinct hours in the order Day, Wind-down, Sleep to save.", systemImage: "exclamationmark.triangle")
                    }
                }
            }
            .gridProbe("schedule-sliders", area: SidebarItem.schedule.rawValue)

            HuemanSurface {
                VStack(alignment: .leading, spacing: Space.md) {
                    HStack {
                        HuemanSectionHeader(title: "Custom preset", caption: "Temperature and brightness by phase")
                        Spacer()
                        if model.preset != .custom {
                            Button("Activate Custom") { model.selectPreset(.custom) }
                                .buttonStyle(.borderedProminent)
                        }
                    }
                    Grid(alignment: .leading, horizontalSpacing: Space.lg, verticalSpacing: Space.sm) {
                        customRow("Day", kelvin: $model.customDayKelvin, brightness: $model.customDayBrightness)
                        customRow("Wind-down", kelvin: $model.customNightKelvin, brightness: $model.customNightBrightness)
                        customRow("Sleep", kelvin: $model.customSleepKelvin, brightness: $model.customSleepBrightness)
                    }
                }
            }
            .gridProbe("custom-phase-sliders", area: SidebarItem.schedule.rawValue)
        }
    }

    private func scheduleField<T>(_ key: WritableKeyPath<CircadianScheduleConfig, T>) -> Binding<T> {
        Binding(get: { (pending ?? model.scheduleConfig)[keyPath: key] }, set: { value in
            var draft = pending ?? model.scheduleConfig
            draft[keyPath: key] = value
            guard draft.hasOrderedPhases else {
                pending = draft
                return
            }
            pending = nil
            model.dayStartHour = draft.dayStartHour
            model.nightStartHour = draft.nightStartHour
            model.sleepStartHour = draft.sleepStartHour
            model.useSleepPhase = draft.useSleepPhase
            model.useSolarSchedule = false
            model.saveAndApply()
        })
    }

    private func scheduleRow(_ title: String, symbol: String, key: WritableKeyPath<CircadianScheduleConfig, Double>) -> some View {
        let value = scheduleField(key)
        return GridRow {
            Label(title, systemImage: symbol)
                .frame(width: 160, alignment: .leading)
            Slider(value: value, in: 0...23.5, step: 0.5)
            .accessibilityLabel(title)
            .accessibilityValue(timeOfDay(value.wrappedValue))
            Text(timeOfDay(value.wrappedValue))
                .font(.subheadline.monospacedDigit())
                .frame(width: 64, alignment: .trailing)
        }
    }

    private func customRow(_ label: String, kelvin: Binding<Int>, brightness: Binding<Int>) -> some View {
        GridRow {
            Text(label)
                .font(.subheadline.weight(.semibold))
                .frame(width: 112, alignment: .leading)
            Slider(value: Binding(get: { Double(kelvin.wrappedValue) }, set: { kelvin.wrappedValue = Int($0); model.preset = .custom; model.saveAndApply() }), in: 0...10000, step: 100)
            Text("\(kelvin.wrappedValue)K").font(.caption.monospacedDigit()).frame(width: 56, alignment: .trailing)
            Slider(value: Binding(get: { Double(brightness.wrappedValue) }, set: { brightness.wrappedValue = Int($0); model.preset = .custom; model.saveAndApply() }), in: 20...120, step: 5)
            Text("\(brightness.wrappedValue)%").font(.caption.monospacedDigit()).frame(width: 48, alignment: .trailing)
        }
    }
}

struct CircadianCurveChart: View {
    let spec: PresetSpecification
    let schedule: CircadianScheduleConfig
    let activeHour: Double

    var body: some View {
        VStack(spacing: Space.sm) {
            Canvas { context, size in
                let height = size.height - 12
                let width = size.width
                for tick in 0...4 {
                    let x = CGFloat(tick) * width / 4
                    var grid = Path()
                    grid.move(to: CGPoint(x: x, y: 0))
                    grid.addLine(to: CGPoint(x: x, y: size.height))
                    context.stroke(grid, with: .color(.secondary.opacity(0.2)), style: StrokeStyle(lineWidth: 1, dash: [3, 4]))
                }
                func sample(_ hour: Double) -> (CGPoint, CGPoint) {
                    let result = CircadianScheduler.evaluate(hourOfDay: hour, spec: spec, schedule: schedule)
                    let x = hour * width / 24
                    return (CGPoint(x: x, y: 6 + height * (1 - Double(result.kelvin) / 10000)),
                            CGPoint(x: x, y: 6 + height * (1 - Double(result.brightnessPercent) / 120)))
                }
                var warmth = Path()
                var light = Path()
                let initial = sample(0)
                warmth.move(to: initial.0)
                light.move(to: initial.1)
                for i in 1...288 {
                    let point = sample(Double(i) / 12)
                    warmth.addLine(to: point.0)
                    light.addLine(to: point.1)
                }
                let warm = HuemanSemantic.chartKelvin
                let cool = HuemanSemantic.chartBrightness
                var fill = warmth
                fill.addLine(to: CGPoint(x: width, y: size.height))
                fill.addLine(to: CGPoint(x: 0, y: size.height))
                fill.closeSubpath()
                context.fill(fill, with: .linearGradient(Gradient(colors: [warm.opacity(0.24), warm.opacity(0.015)]),
                                                        startPoint: .zero, endPoint: CGPoint(x: 0, y: size.height)))
                context.stroke(warmth, with: .color(warm), style: StrokeStyle(lineWidth: 2, lineJoin: .round))
                context.stroke(light, with: .color(cool), style: StrokeStyle(lineWidth: 2, dash: [6, 4]))
                let now = sample(activeHour)
                var marker = Path()
                marker.move(to: CGPoint(x: now.0.x, y: 0))
                marker.addLine(to: CGPoint(x: now.0.x, y: size.height))
                context.stroke(marker, with: .color(.secondary.opacity(0.55)), lineWidth: 1)
                for (point, color) in [(now.0, warm), (now.1, cool)] {
                    let dot = Path(ellipseIn: CGRect(x: point.x - 6, y: point.y - 6, width: 12, height: 12))
                    context.fill(dot, with: .color(color))
                    context.stroke(dot, with: .color(HuemanSemantic.panel), lineWidth: 2)
                }
            }
            HStack(spacing: 0) {
                ForEach(0...4, id: \.self) { index in
                    if index > 0 { Spacer() }
                    Text(String(format: "%02d:00", index * 6))
                }
            }
            .font(.caption.monospacedDigit()).foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Scheduled temperature and brightness over 24 hours")
        .accessibilityValue("Current time on curve \(timeOfDay(activeHour))")
    }
}
