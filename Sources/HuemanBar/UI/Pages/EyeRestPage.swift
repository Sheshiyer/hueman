import AppKit
import SwiftUI
import UniformTypeIdentifiers

struct EyeRestAndPausersPage: View {
    @Environment(AppModel.self) private var model
    @State private var manualRule = false

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: Space.lg) {
            HuemanSurface {
                VStack(alignment: .leading, spacing: Space.xl) {
                    HStack(spacing: Space.lg) {
                        BreakRing(diameter: 60)
                        VStack(alignment: .leading, spacing: Space.xs) {
                            Text(model.restTimerEnabled ? (model.effectiveState.isEffectivelyPaused ? "Timer paused" : "Next break in") : "Reminders off")
                                .font(.callout).foregroundStyle(.secondary)
                            Text(model.breakTimeLabel)
                                .font(HuemanTypography.phaseTitle.monospacedDigit())
                                .contentTransition(.numericText(countsDown: true))
                        }
                        Spacer()
                        Button("Reset") { model.resetRestTimer() }
                            .disabled(model.remainingWorkSeconds == model.restWorkMinutes * 60)
                        Button("Break now") { model.triggerRestBreakNow() }
                            .buttonStyle(.borderedProminent)
                    }
                    Divider()
                    HStack {
                        Toggle("Break reminders", isOn: $model.restTimerEnabled)
                            .toggleStyle(.switch).font(.headline)
                            .onChange(of: model.restTimerEnabled) { _, _ in model.saveAndApply() }
                        Spacer()
                        Text("Look away for \(model.restBreakSeconds) seconds every \(model.restWorkMinutes) minutes.")
                            .font(.callout).foregroundStyle(.secondary)
                    }
                    HStack(spacing: Space.section) {
                        interval("Work", value: $model.restWorkMinutes, unit: "min", range: 10...60)
                        interval("Break", value: $model.restBreakSeconds, unit: "sec", range: 10...120)
                    }
                    .onChange(of: model.restWorkMinutes) { model.resetRestTimer() }
                }
            }
            .gridProbe("rest-timer-card", area: SidebarItem.eyerest.rawValue)

            HuemanSurface {
                VStack(alignment: .leading, spacing: Space.lg) {
                    HStack {
                        VStack(alignment: .leading, spacing: Space.xs) {
                            Text("Pause for apps").font(HuemanTypography.sectionTitle)
                            Text("Show original colors while a selected app is in front.")
                                .font(.callout).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button { chooseApp() } label: { Label("Add app…", systemImage: "plus") }
                    }
                    if model.pauseRules.isEmpty {
                        Text("Add an app to pause filtering automatically.").foregroundStyle(.secondary)
                    }
                    ForEach(model.pauseRules) { rule in
                        PauseRuleRow(rule: rule)
                    }
                    DisclosureGroup("Add by bundle identifier", isExpanded: $manualRule) {
                        HStack(spacing: Space.sm) {
                            TextField("App name", text: $model.newRuleAppName)
                            TextField("Bundle ID", text: $model.newRuleBundleID)
                            Button("Add") { model.addPauseRule(appName: model.newRuleAppName, bundleID: model.newRuleBundleID) }
                                .disabled(model.newRuleAppName.trimmingCharacters(in: .whitespaces).isEmpty || model.newRuleBundleID.trimmingCharacters(in: .whitespaces).isEmpty)
                        }
                        .textFieldStyle(.roundedBorder).padding(.top, Space.sm)
                    }
                    .font(.callout)
                }
            }
            .gridProbe("app-pausers-card", area: SidebarItem.eyerest.rawValue)
        }
    }

    private func interval(_ label: String, value: Binding<Int>, unit: String, range: ClosedRange<Double>) -> some View {
        VStack(spacing: Space.sm) {
            HStack {
                Text(label)
                Spacer()
                Text("\(value.wrappedValue) \(unit)").font(.body.monospacedDigit().weight(.medium))
            }
            Slider(value: Binding(get: { Double(value.wrappedValue) }, set: { value.wrappedValue = Int($0); model.saveAndApply() }),
                   in: range, step: 5)
                .accessibilityLabel("\(label) interval")
                .accessibilityValue("\(value.wrappedValue) \(unit)")
        }
    }

    private func chooseApp() {
        let panel = NSOpenPanel()
        panel.title = "Pause filtering for an app"
        panel.prompt = "Add app"
        panel.allowedContentTypes = [.applicationBundle]
        panel.directoryURL = FileManager.default.urls(for: .applicationDirectory, in: .localDomainMask).first
        panel.allowsMultipleSelection = false
        guard panel.runModal() == .OK, let url = panel.url,
              let bundleID = Bundle(url: url)?.bundleIdentifier else { return }
        model.addPauseRule(appName: url.deletingPathExtension().lastPathComponent, bundleID: bundleID)
    }
}

private struct PauseRuleRow: View {
    @Environment(AppModel.self) private var model
    let rule: AppPauseRule

    var body: some View {
        HStack(spacing: Space.md) {
            if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: rule.bundleID) {
                Image(nsImage: NSWorkspace.shared.icon(forFile: url.path))
                    .resizable().frame(width: 32, height: 32).accessibilityHidden(true)
            } else {
                Image(systemName: "app.dashed").font(.title2).foregroundStyle(.secondary)
                    .frame(width: 32, height: 32).accessibilityHidden(true)
            }
            Text(rule.appName).font(.body.weight(.medium)).lineLimit(1).help(rule.bundleID)
            Spacer()
            Text(rule.category).font(.callout).foregroundStyle(.secondary).lineLimit(1)
            Toggle("Pause for \(rule.appName)", isOn: Binding(
                get: { rule.isEnabled }, set: { model.togglePauseRule(rule.id, isEnabled: $0) }
            )).labelsHidden().toggleStyle(.switch).controlSize(.small)
            Button(role: .destructive) { model.deletePauseRule(rule) } label: {
                Image(systemName: "minus.circle")
            }
            .buttonStyle(.borderless)
            .help("Remove \(rule.appName)")
            .accessibilityLabel("Remove \(rule.appName)")
        }
    }
}
