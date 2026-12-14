import AppKit
import HuemanBarKit
import SwiftUI

@main
struct HuemanBarApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate
    @State private var model = AppModel(storeURL: Store.url)
    @Environment(\.openWindow) private var openWindow

    var body: some Scene {
        Window("Hueman", id: "main") {
            ContentView()
                .environment(model)
                .themed()
                .overlay { if GridOverlay.enabled { GridOverlay() } }
                .frame(minWidth: 920, minHeight: 620)
        }
        .defaultSize(width: 1140, height: 760)
        .windowToolbarStyle(.unified)
        .commands {
            SidebarCommands()
            ToolbarCommands()
            CommandGroup(after: .help) {
                Button("Replay Welcome…") {
                    openWindow(id: "main")
                    model.reopenOnboarding()
                }
                .keyboardShortcut("o", modifiers: [.command, .shift])
            }
            CommandMenu("Circadian Mode") {
                ForEach(AutomationMode.allCases) { m in
                    Button(m.title) { model.selectMode(m) }
                }
                Divider()
                Button(model.mode == .paused ? "Resume Filter" : "Pause Filter") { model.togglePause() }
                    .keyboardShortcut("p", modifiers: [.control, .option, .command])
                Button("Pause for 15 Minutes") { model.scheduleTimedPause(minutes: 15) }
                Button("Pause for 1 Hour") { model.scheduleTimedPause(minutes: 60) }
                Button("Pause Until Tomorrow") { model.scheduleTimedPauseUntilTomorrow() }
                Button("Cycle Next Preset") { model.cycleToNextPreset() }
                    .keyboardShortcut("m", modifiers: [.control, .option, .command])
            }
            CommandMenu("Circadian Presets") {
                ForEach(FilterPresetType.allCases) { p in
                    Button("\(p.title) — \(p.specialty)") { model.selectPreset(p) }
                }
                Divider()
                Button("Warmer (-250K)") { model.stepTemperature(by: -250) }
                    .keyboardShortcut(.leftArrow, modifiers: [.control, .option, .command])
                Button("Cooler (+250K)") { model.stepTemperature(by: 250) }
                    .keyboardShortcut(.rightArrow, modifiers: [.control, .option, .command])
                Button("Brightness Up (+5%)") { model.stepBrightness(by: 5) }
                    .keyboardShortcut(.upArrow, modifiers: [.control, .option, .command])
                Button("Brightness Down (-5%)") { model.stepBrightness(by: -5) }
                    .keyboardShortcut(.downArrow, modifiers: [.control, .option, .command])
            }
        }

        MenuBarExtra {
            MenuBarPopoverView {
                NSApp.activate()
                openWindow(id: "main")
            }
            .environment(model)
            .themed()
        } label: {
            HStack(spacing: 4) {
                Image(systemName: model.effectiveState.isEffectivelyPaused ? "sun.max" : "sun.and.horizon.fill")
                Text(model.menuBarLabelText)
                    .font(.caption.monospacedDigit())
            }
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsView()
                .environment(model)
                .themed()
        }
        .windowResizability(.contentSize)
    }
}

struct MenuBarPopoverView: View {
    @Environment(AppModel.self) private var model
    let openMainWindow: () -> Void

    var body: some View {
        let state = model.effectiveState
        VStack(alignment: .leading, spacing: Space.lg) {
            ZStack(alignment: .leading) {
                DayLandscape(phase: state.phase, showPath: false)
                    .saturation(state.isEffectivelyPaused ? 0.1 : 1)
                VStack(alignment: .leading, spacing: Space.xs) {
                    Text(model.phaseHeading).font(HuemanTypography.heroTitle)
                    Text(state.isEffectivelyPaused ? "Original colors" : "\(state.kelvin) K  ·  \(state.brightnessPercent)%")
                        .font(.callout.weight(.medium).monospacedDigit())
                }
                .environment(\.colorScheme, .dark)
                .padding(Space.lg)
            }
            .frame(height: 100)
            .clipShape(RoundedRectangle(cornerRadius: HuemanRadius.md))
            .gridProbe("menu-scene", area: "menu")
            HStack(spacing: Space.sm) {
                if model.mode != .paused {
                    LightModePicker()
                } else {
                    Text(model.scheduleHint).font(.callout)
                    Spacer()
                }
                PauseControl().fixedSize()
            }
            .gridProbe("menu-mode", area: "menu")
            LightSliders(compact: true)
                .gridProbe("menu-controls", area: "menu")
            Divider()
            Picker("Preset", selection: Binding(get: { model.preset }, set: { model.selectPreset($0) })) {
                ForEach(FilterPresetType.allCases) { preset in
                    Label(preset.title, systemImage: preset.symbolName).tag(preset)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .pickerStyle(.menu)
            HStack {
                Button("Open Hueman…", action: openMainWindow)
                Spacer()
                Button("Quit") {
                    DisplayGammaEngine.shared.restoreSystemCalibration()
                    NSApp.terminate(nil)
                }
            }
        }
        .padding(Space.lg)
        .frame(width: 348)
        .gridArea("menu", inset: Space.lg)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        let env = ProcessInfo.processInfo.environment
        return env["APP_SNAPSHOT"] != nil || SelfTest.requested
    }

    func applicationWillTerminate(_ notification: Notification) {
        DisplayGammaEngine.shared.restoreSystemCalibration()
        if SelfTest.requested { exit(SelfTest.exitCode) }
    }
}

enum Store {
    static var isOverridden: Bool {
        guard let path = ProcessInfo.processInfo.environment["APP_STORE"], !path.isEmpty else { return false }
        let target = URL(fileURLWithPath: path).standardizedFileURL.resolvingSymlinksInPath()
        let temp = URL(fileURLWithPath: "/tmp").resolvingSymlinksInPath()
        return target.path.hasPrefix(temp.path + "/")
    }

    static var url: URL {
        let env = ProcessInfo.processInfo.environment
        if (env["APP_SNAPSHOT"] != nil || env["APP_SEED"] != nil || SelfTest.requested) && !isOverridden {
            print("Refusing test run without an APP_STORE file under /tmp")
            exit(1)
        }
        if let path = ProcessInfo.processInfo.environment["APP_STORE"], !path.isEmpty {
            return URL(fileURLWithPath: path)
        }
        let dir = URL.applicationSupportDirectory.appending(path: "HuemanBar", directoryHint: .isDirectory)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appending(path: "HuemanBar.store")
    }
}
