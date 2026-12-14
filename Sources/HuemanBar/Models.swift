import AppKit
import Foundation
import HuemanBarKit
import Observation
import ServiceManagement
import SwiftUI

// MARK: - 1. Persistent Data Models

struct SavedFilterState: Codable, Equatable {
    var modeRaw: String = AutomationMode.automatic.rawValue
    var presetRaw: String = FilterPresetType.health.rawValue
    var tierRaw: String = ProtectionTier.pro.rawValue
    var manualKelvin: Int = 3400
    var manualBrightness: Int = 80
    var customDayKelvin: Int = 5000
    var customDayBrightness: Int = 100
    var customNightKelvin: Int = 3400
    var customNightBrightness: Int = 80
    var customSleepKelvin: Int = 2700
    var customSleepBrightness: Int = 75
    var dayStartHour: Double = 7.0
    var nightStartHour: Double = 19.0
    var sleepStartHour: Double = 23.0
    var transitionMinutes: Double = 60.0
    var useSleepPhase: Bool = true
    var overlayPigmentRaw: Int = OverlayPigment.orange.rawValue
    var overlayOpacityPercent: Int = 35
    var overlayDimPercent: Int = 10
    var vignetteOpacityPercent: Int = 30
    var vignetteRadiusPercent: Int = 30
    var gammaFixer: Double = 1.0
    var overrideInvertColors: Bool = false
    var overrideGrayscale: Bool = false
    var restTimerEnabled: Bool = true
    var restWorkMinutes: Int = 20
    var restBreakSeconds: Int = 20
    var hasCompletedOnboarding: Bool = false
    var launchAtLoginEnabled: Bool = false
    var showMenuBarText: Bool = true
    var useSolarSchedule: Bool = false
    /// Optional so stores written before these fields existed still decode.
    var soundCuesEnabled: Bool? = true
    var forceOverlayOnAllModes: Bool?
    var pausedModeRaw: String?
    var timedPauseResumeAt: Date?
    /// Per-monitor choices, keyed by a stable display identity.
    var displayProfiles: [String: DisplayProfile]? = [:]
    var updatedAt: Date = .now
}

struct AppPauseRule: Codable, Identifiable, Equatable {
    var id: UUID
    var appName: String
    var bundleID: String
    var category: String
    var isEnabled: Bool
    var createdAt: Date

    init(
        id: UUID = UUID(),
        appName: String,
        bundleID: String,
        category: String = "Color-Critical",
        isEnabled: Bool = true,
        createdAt: Date = .now
    ) {
        self.id = id
        self.appName = appName
        self.bundleID = bundleID
        self.category = category
        self.isEnabled = isEnabled
        self.createdAt = createdAt
    }
}

struct PersistentStorePayload: Codable {
    var state: SavedFilterState
    var pauseRules: [AppPauseRule]
}

// MARK: - 2. Sidebar & Settings Navigation Pages

enum SidebarItem: String, CaseIterable, Identifiable {
    case presets
    case schedule
    case effects
    case displays
    case eyerest
    case diagnostics

    var id: String { rawValue }

    var title: String {
        switch self {
        case .presets: "My light"
        case .schedule: "Schedule"
        case .effects: "Effects"
        case .displays: "Displays"
        case .eyerest: "Eye rest"
        case .diagnostics: "Diagnostics"
        }
    }

    var symbol: String {
        switch self {
        case .presets: "sun.max"
        case .schedule: "calendar"
        case .effects: "circle.lefthalf.filled"
        case .displays: "display.2"
        case .eyerest: "eye"
        case .diagnostics: "waveform.path.ecg"
        }
    }
}

enum SettingsTab: String, CaseIterable, Identifiable {
    case general
    case shortcuts
    case appearance

    var id: String { rawValue }
}

// MARK: - 3. Live Visual Verification Preset

enum VisualTestCase: String, CaseIterable, Identifiable {
    case healthWarm
    case sleepZeroRed
    case readingEInk
    case biohackerInvert
    case darkVignette
    case movieBoost
    case calibratedNeutral

    var id: String { rawValue }

    var title: String {
        switch self {
        case .healthWarm: "Health (3400K)"
        case .sleepZeroRed: "Sleep (0K Red)"
        case .readingEInk: "Reading (E-Ink)"
        case .biohackerInvert: "Biohacker (Invert+0K)"
        case .darkVignette: "Dark (Vignette)"
        case .movieBoost: "Movie (120%)"
        case .calibratedNeutral: "Calibrated (6500K)"
        }
    }

    var symbol: String {
        switch self {
        case .healthWarm: "heart.text.square.fill"
        case .sleepZeroRed: "moon.zzz.fill"
        case .readingEInk: "book.pages.fill"
        case .biohackerInvert: "bolt.heart.fill"
        case .darkVignette: "circle.dashed.inset.filled"
        case .movieBoost: "film.stack.fill"
        case .calibratedNeutral: "checkmark.seal.fill"
        }
    }
}

/// A welcome session edits only its own fields. Display and login changes happen on Save.
struct WelcomeDraft {
    var hours = CircadianScheduleConfig()
    var solar = false
    var tier = ProtectionTier.pro
    var preset = FilterPresetType.health
    var launchAtLogin = false
    var menuText = true
    var reminders = true
    var sounds = true

    mutating func useEstimates(_ enabled: Bool) {
        solar = enabled
        guard enabled else { return }
        let estimate = SolarScheduleEstimator.estimatedHours()
        hours.dayStartHour = estimate.dayStartHour
        hours.nightStartHour = estimate.nightStartHour
        hours.sleepStartHour = estimate.sleepStartHour
    }
}

// MARK: - 4. Main Application Model

@Observable
final class AppModel {
    let storeURL: URL
    var sidebar: SidebarItem = .presets
    var settingsTab: SettingsTab = .general

    // Core Circadian Mode & Preset State
    var mode: AutomationMode = .automatic
    var preset: FilterPresetType = .health
    var tier: ProtectionTier = .pro

    // Manual & Custom Targets
    var manualKelvin: Int = 3400
    var manualBrightness: Int = 80
    var customDayKelvin: Int = 5000
    var customDayBrightness: Int = 100
    var customNightKelvin: Int = 3400
    var customNightBrightness: Int = 80
    var customSleepKelvin: Int = 2700
    var customSleepBrightness: Int = 75

    // Schedule & Preview
    var dayStartHour: Double = 7.0
    var nightStartHour: Double = 19.0
    var sleepStartHour: Double = 23.0
    var transitionMinutes: Double = 60.0
    var useSleepPhase: Bool = true
    var isPreviewingHour: Bool = false
    var previewHourOfDay: Double = 21.5

    // Overlay & Screen Effects
    var overlayPigment: OverlayPigment = .orange
    var overlayOpacityPercent: Int = 35
    var overlayDimPercent: Int = 10
    var vignetteOpacityPercent: Int = 30
    var vignetteRadiusPercent: Int = 30
    var gammaFixer: Double = 1.0
    var overrideInvertColors: Bool = false
    var overrideGrayscale: Bool = false
    var forceOverlayOnAllModes: Bool = false

    // Per-monitor looks, keyed by a stable display identity.
    var displayProfiles: [String: DisplayProfile] = [:]
    var soundCuesEnabled: Bool = true

    // Eye Rest Timer & App Pausers
    var restTimerEnabled: Bool = true
    var restWorkMinutes: Int = 20
    var restBreakSeconds: Int = 20
    var remainingWorkSeconds: Int = 20 * 60
    var isOnBreakReminder: Bool = false
    var pausingAppName: String? = nil
    var pauseRules: [AppPauseRule] = []

    // Onboarding & System Preferences
    var hasCompletedOnboarding: Bool = false
    var isShowingOnboarding: Bool = false
    var onboardingStep = 0
    var welcome = WelcomeDraft()
    var welcomeError: String?
    var launchAtLoginEnabled: Bool = false
    var showMenuBarText: Bool = true
    var activeVisualTest: VisualTestCase? = nil
    var lastTestFeedback: String = "Run a verification test to confirm hardware gamma and overlays on your display."

    var presetsVerifyExpanded: Bool = false
    var useSolarSchedule: Bool = false
    var timedPauseResumeAt: Date? = nil
    private var pausedMode = AutomationMode.automatic
    private var clock = Date()
    var isShowingBreakOverlay: Bool = false

    // New App Pause Rule Sheet/Form
    var newRuleAppName: String = ""
    var newRuleBundleID: String = ""

    private var tickTimer: Timer?

    init(storeURL: URL = Store.url) {
        self.storeURL = storeURL
        loadOrSeedStore()
        // Show onboarding on first interactive launch (skip during automated snapshots/selftests unless requested)
        let env = ProcessInfo.processInfo.environment
        if env["APP_ONBOARDING"] == "1" || (!DisplayGammaEngine.shared.isSimulationMode && !hasCompletedOnboarding) {
            reopenOnboarding()
        }
        applyCurrentDisplayState()
        setupSystemHooks()
        Self.sharedSoundEnabled = soundCuesEnabled
    }

    // MARK: - Computed Specification & Effective Output

    var activeSpecification: PresetSpecification {
        specification(for: preset, tier: tier)
    }

    func specification(for preset: FilterPresetType, tier: ProtectionTier) -> PresetSpecification {
        if preset == .custom {
            return PresetSpecification(
                day: PhaseTarget(kelvin: customDayKelvin, brightnessPercent: customDayBrightness),
                night: PhaseTarget(kelvin: customNightKelvin, brightnessPercent: customNightBrightness),
                sleep: PhaseTarget(kelvin: customSleepKelvin, brightnessPercent: customSleepBrightness),
                invertsColors: overrideInvertColors,
                usesGrayscale: overrideGrayscale,
                usesDarkVignette: false,
                usesOverlayTint: forceOverlayOnAllModes,
                dayOverlayOpacity: overlayOpacityPercent,
                dayOverlayDim: overlayDimPercent,
                nightOverlayOpacity: overlayOpacityPercent,
                nightOverlayDim: overlayDimPercent
            )
        }
        return preset.specification(for: tier)
    }

    var scheduleConfig: CircadianScheduleConfig {
        CircadianScheduleConfig(
            dayStartHour: dayStartHour,
            nightStartHour: nightStartHour,
            sleepStartHour: sleepStartHour,
            transitionDurationMinutes: transitionMinutes,
            useSleepPhase: useSleepPhase
        )
    }

    var currentHourOfDay: Double {
        if isPreviewingHour {
            return previewHourOfDay
        }
        if ProcessInfo.processInfo.environment["APP_SNAPSHOT"] != nil {
            return 21.5
        }
        let cal = Calendar.current
        let h = Double(cal.component(.hour, from: clock))
        let m = Double(cal.component(.minute, from: clock)) / 60.0
        return h + m
    }

    var circadianEvaluation: CircadianEvaluation {
        CircadianScheduler.evaluate(
            hourOfDay: currentHourOfDay,
            spec: activeSpecification,
            schedule: scheduleConfig
        )
    }

    var effectiveState: EffectiveDisplayState {
        let spec = activeSpecification
        let eval = circadianEvaluation

        let targetKelvin: Int
        let targetBrightness: Int

        switch mode {
        case .automatic:
            targetKelvin = eval.kelvin
            targetBrightness = eval.brightnessPercent
        case .manual:
            targetKelvin = manualKelvin
            targetBrightness = manualBrightness
        case .paused:
            targetKelvin = 6500
            targetBrightness = 100
        }

        let inverts = spec.invertsColors || overrideInvertColors
        let grayscale = spec.usesGrayscale || overrideGrayscale
        let vignette = spec.usesDarkVignette
        let overlayOn = spec.usesOverlayTint || forceOverlayOnAllModes

        let effOverlayOpacity: Int
        let effOverlayDim: Int
        if preset == .overlay && !forceOverlayOnAllModes {
            effOverlayOpacity = eval.phase == .day ? spec.dayOverlayOpacity : spec.nightOverlayOpacity
            effOverlayDim = eval.phase == .day ? spec.dayOverlayDim : spec.nightOverlayDim
        } else {
            effOverlayOpacity = overlayOpacityPercent
            effOverlayDim = overlayDimPercent
        }

        return EffectiveDisplayState(
            mode: mode,
            preset: preset,
            tier: tier,
            phase: eval.phase,
            kelvin: targetKelvin,
            brightnessPercent: targetBrightness,
            invertsColors: inverts,
            usesGrayscale: grayscale,
            usesDarkVignette: vignette,
            vignetteOpacityPercent: vignetteOpacityPercent,
            vignetteRadiusPercent: vignetteRadiusPercent,
            usesOverlayTint: overlayOn,
            overlayPigment: overlayPigment,
            overlayOpacityPercent: effOverlayOpacity,
            overlayDimPercent: effOverlayDim,
            gammaFixer: Float(gammaFixer),
            isPausedByAppRule: pausingAppName != nil,
            pausingAppName: pausingAppName
        )
    }

    var menuBarLabelText: String {
        guard showMenuBarText else { return "" }
        let st = effectiveState
        if st.isEffectivelyPaused {
            if timedPauseResumeAt != nil { return "Paused ⏱" }
            return "Paused"
        }
        return "\(st.kelvin)K · \(st.brightnessPercent)%"
    }

    func recommendedPreset(for phase: CircadianPhase) -> FilterPresetType {
        switch phase {
        case .day: .health
        case .night: .health
        case .sleep: .sleep
        }
    }

    func scheduleTimedPause(minutes: Int) {
        if mode != .paused { pausedMode = mode }
        timedPauseResumeAt = Date().addingTimeInterval(TimeInterval(minutes * 60))
        mode = .paused
        saveAndApply()
    }

    func scheduleTimedPauseUntilTomorrow() {
        if mode != .paused { pausedMode = mode }
        let cal = Calendar.current
        var comps = cal.dateComponents([.year, .month, .day], from: Date())
        comps.day = (comps.day ?? 0) + 1
        comps.hour = Int(dayStartHour)
        comps.minute = Int(dayStartHour * 60) % 60
        timedPauseResumeAt = cal.date(from: comps) ?? Date().addingTimeInterval(8 * 3600)
        mode = .paused
        saveAndApply()
    }

    func cancelTimedPause() {
        timedPauseResumeAt = nil
        if mode == .paused { mode = pausedMode }
        saveAndApply()
    }

    func applySolarScheduleIfNeeded() {
        guard useSolarSchedule else { return }
        let hours = SolarScheduleEstimator.estimatedHours()
        dayStartHour = hours.dayStartHour
        nightStartHour = hours.nightStartHour
        sleepStartHour = hours.sleepStartHour
    }

    func snoozeBreak(minutes: Int = 5) {
        isShowingBreakOverlay = false
        isOnBreakReminder = false
        remainingWorkSeconds = max(60, minutes * 60)
    }

    func dismissBreakOverlay() {
        isShowingBreakOverlay = false
        isOnBreakReminder = false
        remainingWorkSeconds = max(1, restWorkMinutes) * 60
        SoundCues.shared.play(.breakEnd)
    }

    // MARK: - User Actions

    func selectMode(_ newMode: AutomationMode) {
        if mode != .paused && newMode == .paused { pausedMode = mode }
        timedPauseResumeAt = nil
        mode = newMode
        saveAndApply()
    }

    func togglePause() {
        selectMode(mode == .paused ? pausedMode : .paused)
    }

    func selectPreset(_ newPreset: FilterPresetType) {
        preset = newPreset
        overrideInvertColors = false
        overrideGrayscale = false
        let spec = activeSpecification
        manualKelvin = spec.night.kelvin
        manualBrightness = spec.night.brightnessPercent
        saveAndApply()
        SoundCues.shared.play(.preset)
    }

    func selectTier(_ newTier: ProtectionTier) {
        tier = newTier
        let spec = activeSpecification
        if mode == .manual {
            manualKelvin = spec.night.kelvin
            manualBrightness = spec.night.brightnessPercent
        }
        saveAndApply()
    }

    /// Runs an immediate visual verification test on the physical display so the user can see the exact LUT/overlay change.
    func runVisualVerification(_ testCase: VisualTestCase) {
        timedPauseResumeAt = nil
        if mode != .paused { pausedMode = mode }
        activeVisualTest = testCase
        overrideInvertColors = false
        overrideGrayscale = false
        forceOverlayOnAllModes = false

        switch testCase {
        case .healthWarm:
            mode = .manual
            preset = .health
            manualKelvin = 3400
            manualBrightness = 80
            lastTestFeedback = "Applied Health Night (3400K · 80% brightness) via CoreGraphics LUT."
        case .sleepZeroRed:
            mode = .manual
            preset = .sleep
            manualKelvin = 0
            manualBrightness = 80
            lastTestFeedback = "Applied Sleep 0K Pure Red (100% blue & green light removed)."
        case .readingEInk:
            mode = .manual
            preset = .reading
            manualKelvin = 3400
            manualBrightness = 85
            lastTestFeedback = "Applied Reading Mode (Warm 3400K + E-Ink Grayscale desaturation)."
        case .biohackerInvert:
            mode = .manual
            preset = .biohacker
            manualKelvin = 0
            manualBrightness = 85
            lastTestFeedback = "Applied Biohacker Mode (Inverted Gamma Ramp 1.0 - t + 0K Red)."
        case .darkVignette:
            mode = .manual
            preset = .dark
            manualKelvin = 3400
            manualBrightness = 85
            lastTestFeedback = "Applied Dark Spotlight Vignette (30% corner opacity + 3400K warm filter)."
        case .movieBoost:
            mode = .manual
            preset = .movie
            manualKelvin = 6500
            manualBrightness = 120
            lastTestFeedback = "Applied Movie Mode (Calibrated 6500K + 120% shadow-lifting gamma boost)."
        case .calibratedNeutral:
            mode = .paused
            lastTestFeedback = "Restored native macOS ColorSync calibration (6500K · 100%)."
        }
        saveAndApply()
    }

    func reopenOnboarding() {
        guard !isShowingOnboarding else { return }
        welcome = WelcomeDraft(
            hours: scheduleConfig, solar: useSolarSchedule, tier: tier, preset: preset,
            launchAtLogin: launchAtLoginEnabled, menuText: showMenuBarText,
            reminders: restTimerEnabled, sounds: soundCuesEnabled
        )
        welcomeError = nil
        onboardingStep = 0
        isShowingOnboarding = true
    }

    func completeOnboarding(skip: Bool = false) {
        guard isShowingOnboarding else { return }
        if skip && hasCompletedOnboarding {
            isShowingOnboarding = false
            return
        }
        var next = currentSettings
        if skip {
            next.modeRaw = AutomationMode.paused.rawValue
        } else {
            guard welcome.hours.hasOrderedPhases else {
                onboardingStep = 0
                return
            }
            next.dayStartHour = welcome.hours.dayStartHour
            next.nightStartHour = welcome.hours.nightStartHour
            next.sleepStartHour = welcome.hours.sleepStartHour
            next.useSleepPhase = welcome.hours.useSleepPhase
            next.useSolarSchedule = welcome.solar
            next.tierRaw = welcome.tier.rawValue
            next.presetRaw = welcome.preset.rawValue
            if !hasCompletedOnboarding {
                next.modeRaw = AutomationMode.automatic.rawValue
            }
            if !hasCompletedOnboarding || welcome.preset != preset || welcome.tier != tier {
                let night = specification(for: welcome.preset, tier: welcome.tier).night
                next.manualKelvin = night.kelvin
                next.manualBrightness = night.brightnessPercent
                if welcome.preset != preset {
                    next.overrideInvertColors = false
                    next.overrideGrayscale = false
                }
            }
            next.showMenuBarText = welcome.menuText
            next.restTimerEnabled = welcome.reminders
            next.soundCuesEnabled = welcome.sounds
            next.launchAtLoginEnabled = welcome.launchAtLogin
        }
        next.hasCompletedOnboarding = true
        do {
            try persist(next)
        } catch {
            welcomeError = "Couldn’t save your choices. Check that Hueman can write to Application Support and try again."
            return
        }
        if next.launchAtLoginEnabled != launchAtLoginEnabled {
            do {
                try updateLoginItem(next.launchAtLoginEnabled)
            } catch {
                next.launchAtLoginEnabled = launchAtLoginEnabled
                welcome.launchAtLogin = launchAtLoginEnabled
                try? persist(currentSettings)
                welcomeError = "Couldn’t change the login item. Review Login Items in System Settings or save without it."
                return
            }
        }
        if !hasCompletedOnboarding { timedPauseResumeAt = nil }
        applySettings(next)
        isShowingOnboarding = false
        applyCurrentDisplayState()
    }

    private func updateLoginItem(_ enabled: Bool) throws {
        guard !DisplayGammaEngine.shared.isSimulationMode else { return }
        if enabled {
            try SMAppService.mainApp.register()
        } else {
            try SMAppService.mainApp.unregister()
        }
    }

    func setLaunchAtLogin(_ enabled: Bool) {
        do {
            try updateLoginItem(enabled)
            launchAtLoginEnabled = enabled
            saveAndApply()
        } catch {
            launchAtLoginEnabled = SMAppService.mainApp.status == .enabled
        }
    }

    func cycleToNextPreset() {
        let all = FilterPresetType.allCases
        if let idx = all.firstIndex(of: preset) {
            let next = all[(idx + 1) % all.count]
            selectPreset(next)
        }
    }

    func stepTemperature(by delta: Int) {
        adjustLight(kelvin: effectiveState.kelvin + delta)
    }

    func stepBrightness(by delta: Int) {
        adjustLight(brightness: effectiveState.brightnessPercent + delta)
    }

    func adjustLight(kelvin: Int? = nil, brightness: Int? = nil) {
        let shown = effectiveState
        timedPauseResumeAt = nil
        manualKelvin = max(0, min(10000, kelvin ?? shown.kelvin))
        manualBrightness = max(10, min(120, brightness ?? shown.brightnessPercent))
        mode = .manual
        saveAndApply()
    }

    func profile(for display: DisplayDescriptor) -> DisplayProfile {
        displayProfiles[display.key] ?? DisplayProfile()
    }

    func setDisplayMode(_ display: DisplayDescriptor, mode: DisplayFilterMode) {
        var profile = profile(for: display)
        profile.mode = mode
        if mode == .custom && displayProfiles[display.key] == nil {
            profile.kelvin = effectiveState.kelvin
            profile.brightnessPercent = effectiveState.brightnessPercent
        }
        displayProfiles[display.key] = profile
        saveAndApply()
    }

    func setDisplayLook(_ display: DisplayDescriptor, kelvin: Int, brightnessPercent: Int) {
        displayProfiles[display.key] = DisplayProfile(
            mode: .custom,
            kelvin: kelvin,
            brightnessPercent: brightnessPercent
        )
        saveAndApply()
    }

    func resetDisplay(_ display: DisplayDescriptor) {
        displayProfiles.removeValue(forKey: display.key)
        saveAndApply()
    }

    func addPauseRule(appName: String, bundleID: String, category: String = "Color-Critical") {
        let cleanName = appName.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanBundle = bundleID.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanName.isEmpty, !cleanBundle.isEmpty else { return }
        if let index = pauseRules.firstIndex(where: { $0.bundleID.caseInsensitiveCompare(cleanBundle) == .orderedSame }) {
            pauseRules[index].isEnabled = true
        } else {
            pauseRules.append(AppPauseRule(appName: cleanName, bundleID: cleanBundle, category: category, isEnabled: true))
        }
        pauseRules.sort { $0.appName.localizedCaseInsensitiveCompare($1.appName) == .orderedAscending }
        newRuleAppName = ""
        newRuleBundleID = ""
        saveAndApply()
        checkFrontmostAppPauser()
    }

    func togglePauseRule(_ id: UUID, isEnabled: Bool) {
        guard let idx = pauseRules.firstIndex(where: { $0.id == id }) else { return }
        pauseRules[idx].isEnabled = isEnabled
        saveAndApply()
        checkFrontmostAppPauser()
    }

    func deletePauseRule(_ rule: AppPauseRule) {
        pauseRules.removeAll { $0.id == rule.id }
        saveAndApply()
        checkFrontmostAppPauser()
    }

    func resetRestTimer() {
        isShowingBreakOverlay = false
        isOnBreakReminder = false
        remainingWorkSeconds = max(1, restWorkMinutes) * 60
    }

    func triggerRestBreakNow() {
        isOnBreakReminder = true
        isShowingBreakOverlay = true
        remainingWorkSeconds = max(5, restBreakSeconds)
        SoundCues.shared.play(.breakStart)
    }

    func handleURL(_ url: URL) {
        guard url.scheme?.lowercased() == "huemanbar" else { return }
        let host = url.host()?.lowercased() ?? ""
        let pathPart = url.pathComponents.dropFirst().first?.lowercased() ?? ""

        switch host {
        case "toggle-pause":
            togglePause()
        case "onboarding":
            reopenOnboarding()
        case "test":
            if let tc = VisualTestCase(rawValue: pathPart) {
                runVisualVerification(tc)
            }
        case "mode":
            if let m = AutomationMode(rawValue: pathPart) {
                selectMode(m)
            }
        case "preset":
            if let p = FilterPresetType(rawValue: pathPart) {
                selectPreset(p)
            }
        default:
            break
        }
    }

    // MARK: - Persistence & System Hooks

    private var currentSettings: SavedFilterState {
        SavedFilterState(
            modeRaw: mode.rawValue,
            presetRaw: preset.rawValue,
            tierRaw: tier.rawValue,
            manualKelvin: manualKelvin,
            manualBrightness: manualBrightness,
            customDayKelvin: customDayKelvin,
            customDayBrightness: customDayBrightness,
            customNightKelvin: customNightKelvin,
            customNightBrightness: customNightBrightness,
            customSleepKelvin: customSleepKelvin,
            customSleepBrightness: customSleepBrightness,
            dayStartHour: dayStartHour,
            nightStartHour: nightStartHour,
            sleepStartHour: sleepStartHour,
            transitionMinutes: transitionMinutes,
            useSleepPhase: useSleepPhase,
            overlayPigmentRaw: overlayPigment.rawValue,
            overlayOpacityPercent: overlayOpacityPercent,
            overlayDimPercent: overlayDimPercent,
            vignetteOpacityPercent: vignetteOpacityPercent,
            vignetteRadiusPercent: vignetteRadiusPercent,
            gammaFixer: gammaFixer,
            overrideInvertColors: overrideInvertColors,
            overrideGrayscale: overrideGrayscale,
            restTimerEnabled: restTimerEnabled,
            restWorkMinutes: restWorkMinutes,
            restBreakSeconds: restBreakSeconds,
            hasCompletedOnboarding: hasCompletedOnboarding,
            launchAtLoginEnabled: launchAtLoginEnabled,
            showMenuBarText: showMenuBarText,
            useSolarSchedule: useSolarSchedule,
            soundCuesEnabled: soundCuesEnabled,
            forceOverlayOnAllModes: forceOverlayOnAllModes,
            pausedModeRaw: mode == .paused ? pausedMode.rawValue : nil,
            timedPauseResumeAt: mode == .paused ? timedPauseResumeAt : nil,
            displayProfiles: displayProfiles,
            updatedAt: .now
        )
    }

    private func persist(_ state: SavedFilterState) throws {
        let payload = PersistentStorePayload(state: state, pauseRules: pauseRules)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        try encoder.encode(payload).write(to: storeURL, options: .atomic)
    }

    func saveAndApply() {
        Self.sharedSoundEnabled = soundCuesEnabled
        try? persist(currentSettings)
        applyCurrentDisplayState()
    }

    func applyCurrentDisplayState() {
        guard hasCompletedOnboarding || !isShowingOnboarding else { return }
        DisplayGammaEngine.shared.apply(
            state: effectiveState,
            profiles: displayProfiles,
            animated: true
        )
    }

    private func loadOrSeedStore() {
        if let data = try? Data(contentsOf: storeURL),
           let payload = try? JSONDecoder().decode(PersistentStorePayload.self, from: data) {
            applySettings(payload.state)
            remainingWorkSeconds = max(1, restWorkMinutes) * 60
            pauseRules = payload.pauseRules
        } else {
            pauseRules = SeedData.defaultPauseRules()
        }
    }

    private func applySettings(_ saved: SavedFilterState) {
        mode = AutomationMode(rawValue: saved.modeRaw) ?? .automatic
        pausedMode = saved.pausedModeRaw == AutomationMode.manual.rawValue ? .manual : .automatic
        timedPauseResumeAt = mode == .paused ? saved.timedPauseResumeAt : nil
        if let until = timedPauseResumeAt, until <= Date() {
            mode = pausedMode
            timedPauseResumeAt = nil
        }
        preset = FilterPresetType(rawValue: saved.presetRaw) ?? .health
        tier = ProtectionTier(rawValue: saved.tierRaw) ?? .pro
        manualKelvin = saved.manualKelvin
        manualBrightness = saved.manualBrightness
        customDayKelvin = saved.customDayKelvin
        customDayBrightness = saved.customDayBrightness
        customNightKelvin = saved.customNightKelvin
        customNightBrightness = saved.customNightBrightness
        customSleepKelvin = saved.customSleepKelvin
        customSleepBrightness = saved.customSleepBrightness
        dayStartHour = saved.dayStartHour
        nightStartHour = saved.nightStartHour
        sleepStartHour = saved.sleepStartHour
        transitionMinutes = saved.transitionMinutes
        useSleepPhase = saved.useSleepPhase
        overlayPigment = OverlayPigment(rawValue: saved.overlayPigmentRaw) ?? .orange
        overlayOpacityPercent = saved.overlayOpacityPercent
        overlayDimPercent = saved.overlayDimPercent
        vignetteOpacityPercent = saved.vignetteOpacityPercent
        vignetteRadiusPercent = saved.vignetteRadiusPercent
        gammaFixer = saved.gammaFixer
        overrideInvertColors = saved.overrideInvertColors
        overrideGrayscale = saved.overrideGrayscale
        restTimerEnabled = saved.restTimerEnabled
        restWorkMinutes = saved.restWorkMinutes
        restBreakSeconds = saved.restBreakSeconds
        hasCompletedOnboarding = saved.hasCompletedOnboarding
        launchAtLoginEnabled = saved.launchAtLoginEnabled
        showMenuBarText = saved.showMenuBarText
        useSolarSchedule = saved.useSolarSchedule
        soundCuesEnabled = saved.soundCuesEnabled ?? true
        forceOverlayOnAllModes = saved.forceOverlayOnAllModes ?? false
        displayProfiles = saved.displayProfiles ?? [:]
        Self.sharedSoundEnabled = soundCuesEnabled
    }

    private func setupSystemHooks() {
        guard !DisplayGammaEngine.shared.isSimulationMode else { return }
        GlobalHotkeyCenter.shared.onAction = { [weak self] action in
            guard let self else { return }
            switch action {
            case .togglePause:
                self.togglePause()
            case .cyclePreset:
                self.cycleToNextPreset()
            case .tempWarmer:
                self.stepTemperature(by: -250)
            case .tempCooler:
                self.stepTemperature(by: 250)
            case .brightnessUp:
                self.stepBrightness(by: 5)
            case .brightnessDown:
                self.stepBrightness(by: -5)
            }
        }
        GlobalHotkeyCenter.shared.registerDefaultShortcuts()

        NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.checkFrontmostAppPauser()
            }
        }

        NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.applyCurrentDisplayState()
            }
        }

        tickTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.onSecondTick()
            }
        }
    }

    private func onSecondTick() {
        let now = Date()
        if !Calendar.current.isDate(now, equalTo: clock, toGranularity: .minute) {
            clock = now
        }
        if let resumeAt = timedPauseResumeAt, now >= resumeAt {
            cancelTimedPause()
        }

        advanceRestTimer()
        if Int(Date().timeIntervalSince1970) % 30 == 0 {
            applyCurrentDisplayState()
        }
    }

    func advanceRestTimer() {
        guard !isShowingOnboarding, isOnBreakReminder || (restTimerEnabled && !effectiveState.isEffectivelyPaused) else { return }
        remainingWorkSeconds -= 1
        guard remainingWorkSeconds <= 0 else { return }
        if isOnBreakReminder { dismissBreakOverlay() } else { triggerRestBreakNow() }
    }

    func checkFrontmostAppPauser() {
        guard let front = NSWorkspace.shared.frontmostApplication,
              let bundleID = front.bundleIdentifier else {
            if pausingAppName != nil {
                pausingAppName = nil
                applyCurrentDisplayState()
            }
            return
        }
        if let matched = pauseRules.first(where: { $0.isEnabled && $0.bundleID.caseInsensitiveCompare(bundleID) == .orderedSame }) {
            if pausingAppName != matched.appName {
                pausingAppName = matched.appName
                applyCurrentDisplayState()
            }
        } else if pausingAppName != nil {
            pausingAppName = nil
            applyCurrentDisplayState()
        }
    }
}
