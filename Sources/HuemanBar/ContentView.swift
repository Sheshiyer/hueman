import AppKit
import HuemanBarKit
import SwiftUI

struct ContentView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        @Bindable var model = model
        ZStack {
            NavigationSplitView {
                SidebarView()
                    .navigationSplitViewColumnWidth(min: 184, ideal: 208, max: 248)
            } detail: {
                ScrollView {
                    VStack(alignment: .leading, spacing: Space.lg) {
                        switch model.sidebar {
                        case .presets:
                            PresetsHomePage()
                        case .schedule:
                            LightAndSchedulePage()
                        case .effects:
                            OverlayAndEffectsPage()
                        case .displays:
                            DisplaysPage()
                        case .eyerest:
                            EyeRestAndPausersPage()
                        case .diagnostics:
                            DiagnosticsPage()
                        }
                    }
                    .padding(Space.margin)
                    .gridArea(model.sidebar.rawValue, inset: Space.margin)
                }
                .background(HuemanSemantic.canvas)
                .navigationTitle(model.sidebar.title)
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        if model.mode != .paused {
                            LightModePicker()
                                .frame(width: 184)
                        }
                    }
                    ToolbarItem(placement: .primaryAction) {
                        PauseControl().fixedSize()
                    }
                }
            }

            if model.isShowingBreakOverlay {
                BreakOverlayView()
                    .environment(model)
                    .transition(.opacity)
            }
        }
        .sheet(isPresented: $model.isShowingOnboarding) {
            OnboardingSheetView()
                .environment(model)
        }
        .noInitialFocus()
        .onOpenURL { model.handleURL($0) }
        .task {
            SelfTest.runIfRequested(model: model)
            Snapshot.runIfRequested(model: model, openSettings: openSettings)
        }
    }
}

private struct SidebarView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        @Bindable var model = model
        List(selection: $model.sidebar) {
            Section("Light") {
                rows([.presets, .schedule, .effects])
            }
            Section("Workspace") {
                rows([.displays, .eyerest, .diagnostics])
            }
        }
        .listStyle(.sidebar)
        .environment(\.defaultMinListRowHeight, 36)
        .safeAreaInset(edge: .top) {
            HStack(spacing: Space.sm) {
                Image(nsImage: NSApp.applicationIconImage)
                    .resizable().frame(width: 40, height: 40)
                    .accessibilityHidden(true)
                Text("Hueman").font(HuemanTypography.heroTitle)
                Spacer()
            }
            .padding(.horizontal, Space.lg)
            .padding(.top, Space.md)
            .padding(.bottom, Space.sm)
        }
        .safeAreaInset(edge: .bottom) {
            VStack(alignment: .leading, spacing: Space.lg) {
                if model.restTimerEnabled {
                    Button { model.sidebar = .eyerest } label: {
                        HStack(spacing: Space.md) {
                            BreakRing(diameter: 36)
                            VStack(alignment: .leading, spacing: Space.xs) {
                                Text(model.isOnBreakReminder ? "Break ends in" : (model.effectiveState.isEffectivelyPaused ? "Timer paused" : "Next break"))
                                    .font(.callout).foregroundStyle(.secondary)
                                Text(model.breakTimeLabel).font(.headline.monospacedDigit())
                            }
                            Spacer(minLength: 0)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .help("Open eye rest")
                }
                Divider()
                HStack {
                    Button { openSettings() } label: {
                        Label("Settings", systemImage: "gearshape")
                    }
                    .buttonStyle(.plain)
                    Spacer()
                    Button { model.reopenOnboarding() } label: {
                        Image(systemName: "questionmark.circle")
                    }
                    .help("Replay welcome")
                    .accessibilityLabel("Replay welcome")
                    .buttonStyle(.plain)
                }
            }
            .padding(Space.xl)
        }
    }

    private func rows(_ items: [SidebarItem]) -> some View {
        ForEach(items) { item in
            NavigationLink(value: item) {
                Label(item.title, systemImage: item.symbol)
                    .font(.system(size: 14, weight: item == model.sidebar ? .semibold : .regular))
            }
        }
    }
}
