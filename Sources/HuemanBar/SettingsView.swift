import HuemanBarKit
import SwiftUI

struct SettingsView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        TabView(selection: $model.settingsTab) {
            Tab("General", systemImage: "gearshape", value: .general) {
                GeneralSettings()
                    .environment(model)
            }
            Tab("Shortcuts", systemImage: "command", value: .shortcuts) {
                ShortcutsSettings()
                    .environment(model)
            }
            Tab("Appearance", systemImage: "paintbrush", value: .appearance) {
                AppearanceSettings()
            }
        }
        .scenePadding()
        .frame(width: 520)
        .noInitialFocus()
    }
}

private struct GeneralSettings: View {
    @Environment(AppModel.self) private var model
    @Environment(\.openWindow) private var openWindow
    @Environment(\.dismiss) private var dismiss

    private var canIncludeSleep: Bool {
        var hours = model.scheduleConfig
        hours.useSleepPhase = true
        return hours.hasOrderedPhases
    }

    var body: some View {
        @Bindable var model = model
        Form {
            Picker("Warmth", selection: Binding(
                get: { model.tier },
                set: { model.selectTier($0) }
            )) {
                ForEach(ProtectionTier.allCases) { tier in
                    Text(tier.title).tag(tier)
                }
            }

            Toggle("Launch Hueman at login", isOn: Binding(
                get: { model.launchAtLoginEnabled },
                set: { model.setLaunchAtLogin($0) }
            ))

            Toggle("Show temperature and brightness in the menu bar", isOn: $model.showMenuBarText)
                .onChange(of: model.showMenuBarText) { _, _ in model.saveAndApply() }

            Toggle("Include sleep", isOn: $model.useSleepPhase)
                .disabled(!model.useSleepPhase && !canIncludeSleep)
                .onChange(of: model.useSleepPhase) { _, _ in model.saveAndApply() }
            if !model.useSleepPhase && !canIncludeSleep {
                Text("Set Sleep after Wind-down in Schedule to include it.")
                    .foregroundStyle(.secondary)
            }

            Toggle("Break reminders", isOn: $model.restTimerEnabled)
                .onChange(of: model.restTimerEnabled) { _, _ in model.saveAndApply() }

            Toggle("Quiet sounds", isOn: $model.soundCuesEnabled)
                .onChange(of: model.soundCuesEnabled) { _, _ in model.saveAndApply() }

            LabeledContent("Welcome") {
                Button("Replay welcome") {
                    dismiss()
                    openWindow(id: "main")
                    model.reopenOnboarding()
                }
            }
        }
        .formStyle(.grouped)
        .fitsContent()
        .gridArea("settings-general")
    }
}

private struct ShortcutsSettings: View {
    var body: some View {
        Form {
            LabeledContent("Pause or resume") {
                Text("⌃⌥⌘P").font(.body.monospaced())
            }
            LabeledContent("Next preset") {
                Text("⌃⌥⌘M").font(.body.monospaced())
            }
            LabeledContent("Warmer / cooler") {
                Text("⌃⌥⌘← / ⌃⌥⌘→").font(.body.monospaced())
            }
            LabeledContent("Brighter / dimmer") {
                Text("⌃⌥⌘↑ / ⌃⌥⌘↓").font(.body.monospaced())
            }
            LabeledContent("URL example") {
                Text("huemanbar://preset/reading").font(.caption.monospaced())
                    .foregroundStyle(.secondary).textSelection(.enabled)
            }
        }
        .formStyle(.grouped)
        .fitsContent()
        .gridArea("settings-shortcuts")
    }
}
