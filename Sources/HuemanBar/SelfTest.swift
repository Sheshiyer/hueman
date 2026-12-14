import AppKit
import HuemanBarKit

@MainActor
enum SelfTest {
    static var requested: Bool { CommandLine.arguments.contains("--selftest") }
    static var exitCode: Int32 = 0
    private static var failures = 0
    private static var count = 0

    static func runIfRequested(model: AppModel) {
        guard requested else { return }
        setvbuf(stdout, nil, _IOLBF, 0)
        guard Store.isOverridden else {
            print("SELFTEST refused: set APP_STORE to a file in /tmp")
            finish(code: 1)
            return
        }
        Task {
            try? await Task.sleep(for: .seconds(0.4))

            // 1. Verify all 3 modes
            model.selectMode(.automatic)
            check("Automatic mode activates", model.mode == .automatic)
            model.selectMode(.manual)
            check("Manual mode activates", model.mode == .manual)
            model.selectMode(.paused)
            check("Paused mode restores 6500K / 100%", model.effectiveState.kelvin == 6500 && model.effectiveState.brightnessPercent == 100)
            model.selectMode(.automatic)

            // 2. Verify all 11 presets in HuemanBar Max tier
            model.selectTier(.pro)
            for p in FilterPresetType.allCases {
                model.selectPreset(p)
                check("Preset \(p.title) selects cleanly", model.preset == p)
            }

            // 3. Verify specific HuemanBar preset signatures
            model.selectPreset(.biohacker)
            check("Biohacker enables 0K red + color inversion", model.effectiveState.invertsColors && model.activeSpecification.night.kelvin == 0)

            model.selectPreset(.reading)
            check("Reading enables E-Ink Grayscale", model.effectiveState.usesGrayscale)

            model.selectPreset(.movie)
            check("Movie sets 6500K / 120% brightness boost", model.activeSpecification.night.brightnessPercent == 120)

            model.selectPreset(.dark)
            check("Dark enables radial vignette spotlight", model.effectiveState.usesDarkVignette)

            model.selectPreset(.overlay)
            check("Overlay enables Color Therapy tint", model.effectiveState.usesOverlayTint)

            // 4. Verify URL routing
            if let url = URL(string: "huemanbar://preset/health") {
                model.handleURL(url)
                check("URL huemanbar://preset/health switches to Health", model.preset == .health)
            }

            // 6. Verify Live Visual Verification Test Cases & Onboarding
            for tc in VisualTestCase.allCases {
                model.runVisualVerification(tc)
                check("Visual verification \(tc.title) applies cleanly", model.activeVisualTest == tc)
            }
            model.reopenOnboarding()
            check("Onboarding sheet opens on request", model.isShowingOnboarding)
            let original = try? Data(contentsOf: model.storeURL)
            model.welcome.useEstimates(true)
            check("Solar estimates stay selected", model.welcome.solar && model.welcome.hours.hasOrderedPhases)
            model.welcome.solar = false
            model.welcome.hours = CircadianScheduleConfig(dayStartHour: 8, nightStartHour: 22, sleepStartHour: 21)
            model.completeOnboarding()
            check("Conflicting hours cannot finish", model.isShowingOnboarding && !model.hasCompletedOnboarding)
            model.welcome.hours.nightStartHour = 18
            model.welcome.hours.sleepStartHour = 22
            model.welcome.tier = .standard
            model.welcome.preset = .reading
            model.welcome.reminders = false
            model.welcome.launchAtLogin = true
            check("Editing welcome leaves the live look and store alone",
                  model.mode == .paused && !model.launchAtLoginEnabled && original == (try? Data(contentsOf: model.storeURL)))
            model.completeOnboarding()
            let restored = AppModel(storeURL: model.storeURL)
            check("First run saves Automatic and stays complete after reload",
                  restored.hasCompletedOnboarding && restored.mode == .automatic && !model.isShowingOnboarding)
            check("Hours, look and options survive reload",
                  restored.scheduleConfig == model.welcome.hours && restored.tier == .standard &&
                  restored.preset == .reading && !restored.restTimerEnabled && restored.launchAtLoginEnabled)
            let noon = CircadianScheduler.evaluate(hourOfDay: 12, spec: restored.activeSpecification, schedule: restored.scheduleConfig)
            let evening = CircadianScheduler.evaluate(hourOfDay: 20, spec: restored.activeSpecification, schedule: restored.scheduleConfig)
            check("Automatic uses welcome curve", noon.kelvin == 6000 && evening.kelvin == 4400)

            model.selectMode(.manual)
            model.stepTemperature(by: 250)
            let manual = model.manualKelvin
            model.reopenOnboarding()
            model.welcome.preset = .sleep
            model.welcome.launchAtLogin = false
            model.completeOnboarding(skip: true)
            check("Cancel discards changes", model.mode == .manual && model.preset == .reading && model.launchAtLoginEnabled)
            model.reopenOnboarding()
            model.welcome.hours.dayStartHour = 7.5
            model.completeOnboarding()
            check("Saving hours on replay preserves Manual", model.mode == .manual && model.manualKelvin == manual && model.dayStartHour == 7.5)
            let skippedURL = model.storeURL.appendingPathExtension("skip")
            let fresh = AppModel(storeURL: skippedURL)
            fresh.reopenOnboarding()
            fresh.welcome.hours.dayStartHour = 10
            fresh.completeOnboarding(skip: true)
            let skipped = AppModel(storeURL: skippedURL)
            check("Start Paused discards drafts and stays paused after reload",
                  skipped.hasCompletedOnboarding && skipped.mode == .paused && skipped.dayStartHour == 7)
            try? FileManager.default.removeItem(at: skippedURL)
            let unwritable = AppModel(storeURL: model.storeURL.appendingPathComponent("unwritable"))
            unwritable.reopenOnboarding()
            unwritable.completeOnboarding()
            check("A failed save keeps welcome open", unwritable.isShowingOnboarding && unwritable.welcomeError != nil)
            model.selectMode(.automatic)

            model.scheduleTimedPause(minutes: 15)
            check("Timed pause sets paused mode", model.mode == .paused && model.timedPauseResumeAt != nil)
            model.cancelTimedPause()
            check("Cancel timed pause restores automatic", model.mode == .automatic && model.timedPauseResumeAt == nil)
            let currentBrightness = model.effectiveState.brightnessPercent
            model.adjustLight(kelvin: 4120)
            check("Temperature keeps the current brightness", model.mode == .manual && model.manualBrightness == currentBrightness)
            model.adjustLight(brightness: 63)
            check("Brightness keeps the current temperature", model.manualKelvin == 4120)
            model.forceOverlayOnAllModes = true
            model.scheduleTimedPause(minutes: 15)
            let paused = AppModel(storeURL: model.storeURL)
            check("Timed pause survives relaunch", paused.mode == .paused && paused.timedPauseResumeAt == model.timedPauseResumeAt)
            paused.togglePause()
            check("Overlay and manual light survive relaunch", paused.mode == .manual && paused.effectiveState.usesOverlayTint && paused.manualBrightness == 63)
            model.forceOverlayOnAllModes = false
            model.togglePause()
            check("Resume restores the manual look", model.mode == .manual && model.effectiveState.brightnessPercent == 63 && model.timedPauseResumeAt == nil)
            model.selectMode(.automatic)

            let solar = SolarScheduleEstimator.estimatedHours()
            check("Solar schedule returns ordered hours", solar.dayStartHour < solar.nightStartHour)

            let display = DisplayDescriptor(
                id: 1,
                key: "selftest-display",
                name: "Self Test Display",
                resolution: "1920×1080",
                isMain: false,
                isBuiltin: false,
                gammaCapacity: 256,
                frame: .zero
            )
            model.setDisplayMode(display, mode: .custom)
            model.setDisplayLook(display, kelvin: 2700, brightnessPercent: 60)
            let saved = model.profile(for: display)
            check("Custom display keeps its own look", saved.mode == .custom && saved.kelvin == 2700 && saved.brightnessPercent == 60)
            let offLook = DisplayProfile(mode: .off).look(mainKelvin: 3400, mainBrightnessPercent: 80, paused: false)
            check("Off display returns to calibrated", offLook.kelvin == 6500 && !offLook.isFiltered)
            model.resetDisplay(display)
            check("Reset display follows the main look", model.profile(for: display).mode == .follow)

            model.addPauseRule(appName: "Example", bundleID: "com.example.Test")
            model.addPauseRule(appName: "Example", bundleID: "com.example.test")
            check("Each app has one pause rule", model.pauseRules.filter { $0.appName == "Example" }.count == 1)
            model.restTimerEnabled = false
            model.triggerRestBreakNow()
            check("Break overlay opens", model.isShowingBreakOverlay && model.isOnBreakReminder)
            for _ in 0..<model.restBreakSeconds { model.advanceRestTimer() }
            check("Manual break ends with reminders disabled", !model.isShowingBreakOverlay && model.remainingWorkSeconds == model.restWorkMinutes * 60)

            print(failures == 0 ? "SELFTEST PASS \(count) checks" : "SELFTEST FAIL \(failures) of \(count) checks")
            finish(code: failures == 0 ? 0 : 1)
        }
    }

    private static func check(_ name: String, _ ok: Bool, _ detail: String = "") {
        count += 1
        if !ok { failures += 1 }
        print(ok ? "PASS \(name)" : "FAIL \(name)\(detail.isEmpty ? "" : ": \(detail)")")
    }

    static func finish(code: Int32) {
        exitCode = code
        for window in NSApp.windows { if let sheet = window.attachedSheet { window.endSheet(sheet) } }
        Darwin.exit(code)
    }
}
