# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Build & Run

```bash
swift build          # compile (SPM, targets macOS 14+)
swift run            # build & launch
./.build/debug/Pomodoro &   # run the built binary directly
```

No tests, linters, or formatters are configured. This is a Swift Package Manager project—open `Package.swift` in Xcode to get full IDE support. The `Pomodoro.xcodeproj` directory was removed; it was never functional.

## Architecture

A single-window macOS menu bar app with a Pomodoro timer.

**App entry** (`PomodoroApp.swift`): `@main` SwiftUI `App` with two scenes—`Window("番茄钟")` for the main UI and a `MenuBarExtra` showing countdown in the menu bar. A single `PomodoroTimer` instance is created as `@StateObject` and passed via `.environmentObject()` to all views.

**Core timer** (`PomodoroTimer`): `ObservableObject` driven by `Timer.publish(every: 1)`. Settings persisted to `UserDefaults` via manual get/set methods (not `@AppStorage`, because `PomodoroTimer` is a class outside the View hierarchy). The timer owns a `StatisticsStore` instance. State machine: `idle → work → shortBreak → work → … → longBreak` (every N completed work sessions). Each phase auto-starts the next on completion.

**State** (`PomodoroState`): Enum with cases `idle`, `work`, `shortBreak`, `longBreak`. Provides Chinese UI labels ("就绪", "专注中", …) and emoji icons.

**Statistics** (`StatisticsStore`): `ObservableObject` persisting `[yyyy-MM-dd: count]` as JSON in `UserDefaults`. Provides `todayCount`, `weekCount`, and `weekData` (7-day tuples for `Charts` bar marks).

**Services** (singletons):
- `NotificationService` — wraps `UNUserNotificationCenter`. The `center` is a lazy computed property that returns `nil` when `Bundle.main.bundleIdentifier` is absent (SPM CLI builds lack an app bundle). All calls guard against nil.
- `SoundService` — `NSSound.beep()` on phase completion.

**Views**:
- `ContentView` — circular progress ring (`Circle().trim()` animated), time display, play/pause/skip/reset controls, toolbar with Settings (popover), Statistics (popover), and Pin (window float toggle)
- `SettingsView` — popover with text fields for work/break durations and toggles for sound/notification; applies on an explicit "应用" button
- `StatisticsView` — popover with today/this-week `StatCard` summaries and a 7-day `Chart` bar chart

## Git Push

iKuuuVPN's transparent proxy intercepts git HTTPS connections (TLS handshake timeout). Push with:

```bash
git -c http.proxy= -c https.proxy= push origin main
```

GitHub credentials are stored in `~/.git-credentials` (HTTPS + personal access token). GitHub CLI is installed at `~/.local/bin/gh`, auth configured in `~/.config/gh/hosts.yml`. Remote is `github.com/zhouf445/FirstPomodoro`.
