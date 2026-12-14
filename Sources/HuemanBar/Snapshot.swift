import AppKit
import HuemanBarKit
import IOKit.pwr_mgt
import SwiftUI

/// Screenshot mode for agents.
///   APP_STORE=/tmp/test.store APP_SNAPSHOT=/tmp/shots ~/Applications/HuemanBar.app/Contents/MacOS/HuemanBar
/// writes <page>-light.png and <page>-dark.png for every sidebar page, and
/// settings-<tab>-light.png and settings-<tab>-dark.png for every Settings tab, then quits.
/// Each PNG gets a <page>-<mode>-layout.json with the grid probes (tools/check-layout.swift).
/// APP_SNAPSHOT_PAGES=presets,menu limits the pages. Use "phases" for small-window checks.
/// Add APP_ACCENT=<id> to see the pages in another accent.
enum Snapshot {
    static func runIfRequested(model: AppModel, openSettings: OpenSettingsAction) {
        let env = ProcessInfo.processInfo.environment
        guard let dir = env["APP_SNAPSHOT"], !dir.isEmpty else { return }
        // Snapshots never run against the real database.
        guard Store.isOverridden else {
            print("SNAPSHOT refused: set APP_STORE to a file in /tmp")
            NSApp.terminate(nil)
            return
        }
        let tokens = env["APP_SNAPSHOT_PAGES"].map { Set($0.split(separator: ",").map(String.init)) }
        // "all" means every sidebar page (plus other tokens like settings / onboarding).
        let captureAllPages = tokens == nil || tokens?.contains("all") == true
        let only = tokens
        Task {
            // A sleeping display gives screencapture nothing. Declaring user
            // activity wakes it; the assertion keeps it on until the run quits.
            var activity: IOPMAssertionID = 0
            IOPMAssertionDeclareUserActivity("Snapshots" as CFString, kIOPMUserActiveLocal, &activity)
            var awake: IOPMAssertionID = 0
            IOPMAssertionCreateWithName(kIOPMAssertionTypePreventUserIdleDisplaySleep as CFString,
                                        IOPMAssertionLevel(kIOPMAssertionLevelOn), "Snapshots" as CFString, &awake)
            try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
            if only?.contains("artwork") == true {
                for (phase, name) in [(CircadianPhase.day, "day"), (.night, "night"), (.sleep, "sleep")] {
                    let renderer = ImageRenderer(content: DayLandscape(phase: phase).frame(width: 680, height: 132))
                    renderer.scale = 2
                    guard let image = renderer.cgImage,
                          let png = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:]) else {
                        print("SNAPSHOT failed to render \(name)")
                        continue
                    }
                    try? png.write(to: URL(fileURLWithPath: "\(dir)/sky-\(name).png"))
                }
            }
            NSApp.activate()
            try? await Task.sleep(for: .seconds(1.5))
            for mode in ["light", "dark"] {
                NSApp.appearance = NSAppearance(named: mode == "light" ? .aqua : .darkAqua)
                for page in SidebarItem.allCases where captureAllPages || only?.contains(page.rawValue) == true {
                    model.sidebar = page
                    try? await Task.sleep(for: .seconds(0.8))
                    await capture(to: "\(dir)/\(page.rawValue)-\(mode).png")
                }
            }
            if only?.contains("phases") == true, let window = NSApp.windows.first(where: { $0.canBecomeMain && !$0.isSheet }) {
                let previousFrame = window.frame
                window.setContentSize(NSSize(width: 920, height: 620))
                model.sidebar = .presets
                model.isPreviewingHour = true
                for (label, hour) in [("day", 12.0), ("sleep", 3.0), ("paused", 20.0)] {
                    model.previewHourOfDay = hour
                    if label == "paused" { model.togglePause() }
                    try? await Task.sleep(for: .seconds(0.8))
                    await capture(to: "\(dir)/presets-\(label).png", window: window)
                }
                model.togglePause()
                model.isPreviewingHour = false
                window.setFrame(previousFrame, display: true)
            }
            if only == nil || only?.contains("all") == true || only?.contains("menu") == true {
                let panel = NSPanel(contentRect: .zero, styleMask: .borderless, backing: .buffered, defer: false)
                panel.isReleasedWhenClosed = false
                let view = NSHostingView(rootView: MenuBarPopoverView(openMainWindow: {})
                    .environment(model).themed().background(HuemanSemantic.panel))
                panel.contentView = view
                panel.setContentSize(view.fittingSize)
                panel.center()
                panel.orderFront(nil)
                for mode in ["light", "dark"] {
                    NSApp.appearance = NSAppearance(named: mode == "light" ? .aqua : .darkAqua)
                    try? await Task.sleep(for: .seconds(0.8))
                    await capture(to: "\(dir)/menu-\(mode).png", window: panel)
                }
                panel.close()
            }
            if only == nil || only?.contains("all") == true || only?.contains("onboarding") == true {
                for mode in ["light", "dark"] {
                    NSApp.appearance = NSAppearance(named: mode == "light" ? .aqua : .darkAqua)
                    model.sidebar = .presets
                    model.reopenOnboarding()
                    for step in OnboardingSheetView.steps.indices {
                        model.onboardingStep = step
                        try? await Task.sleep(for: .seconds(0.8))
                        let suffix = step == 0 ? "" : "-\(step + 1)"
                        let sheet = NSApp.windows.first { $0.isSheet && $0.isVisible }
                        await capture(to: "\(dir)/onboarding\(suffix)-\(mode).png", window: sheet)
                    }
                    // Both appearances show a fresh first run, without persisting a skip.
                    model.isShowingOnboarding = false
                    try? await Task.sleep(for: .seconds(0.4))
                }
            }
            if only == nil || only?.contains("all") == true || only?.contains("settings") == true {
                let main = NSApp.windows.first { $0.canBecomeMain && !$0.isSheet }
                openSettings()
                try? await Task.sleep(for: .seconds(1))
                for mode in ["light", "dark"] {
                    NSApp.appearance = NSAppearance(named: mode == "light" ? .aqua : .darkAqua)
                    for tab in SettingsTab.allCases {
                        model.settingsTab = tab
                        try? await Task.sleep(for: .seconds(0.8))
                        // The Settings scene's window has a real title bar; skip menu-bar panels and status items.
                        let settings = NSApp.windows.first {
                            $0.isVisible && $0 !== main && !$0.isSheet
                                && $0.styleMask.contains(.titled) && $0.frame.width > 300
                        }
                        await capture(to: "\(dir)/settings-\(tab.rawValue)-\(mode).png", window: settings)
                    }
                }
            }
            print("SNAPSHOT done \(dir)")
            // An open sheet refuses terminate, and the run would wait forever.
            for window in NSApp.windows { if let sheet = window.attachedSheet { window.endSheet(sheet) } }
            NSApp.terminate(nil)
        }
    }

    /// Captures the real window with screencapture, so glass, sidebars, and
    /// materials look exactly as on screen. That needs Screen Recording
    /// permission for the app that started this one (your terminal, or Claude).
    /// Without it, falls back to drawing the view hierarchy, which leaves
    /// sidebars and glass blank.
    private static func capture(to path: String, window: NSWindow? = nil) async {
        // Another app can hide this one while snapshots run (computer use hides
        // apps it does not control). Hidden windows cannot be captured.
        if NSApp.isHidden { NSApp.unhideWithoutActivation() }
        guard let window = window ?? NSApp.windows.first(where: { $0.canBecomeMain && !$0.isSheet }) else {
            print("SNAPSHOT no window")
            return
        }
        // Active, like a window someone is using: real accent colors and focus rings.
        NSApp.activate()
        window.makeKeyAndOrderFront(nil)
        try? await Task.sleep(for: .milliseconds(180))
        let size = window.contentView?.bounds.size ?? .zero
        GridProbes.shared.write(to: path.replacingOccurrences(of: ".png", with: "-layout.json"), window: size)
        try? FileManager.default.removeItem(atPath: path)
        // The first capture of a run sometimes misses the window. Try three times.
        for _ in 1...3 {
            let shot = Process()
            shot.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
            shot.arguments = ["-x", "-o", "-l", String(window.windowNumber), path]
            try? shot.run()
            shot.waitUntilExit()
            if FileManager.default.fileExists(atPath: path) {
                print("SNAPSHOT \(path)")
                return
            }
            try? await Task.sleep(for: .milliseconds(500))
        }
        guard let view = window.contentView?.superview ?? window.contentView,
              let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return }
        view.cacheDisplay(in: view.bounds, to: rep)
        if let data = rep.representation(using: .png, properties: [:]) {
            try? data.write(to: URL(fileURLWithPath: path))
            print("SNAPSHOT \(path) (fallback: no Screen Recording permission, sidebars and glass are blank)")
        }
    }
}
