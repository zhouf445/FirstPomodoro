import SwiftUI
import Combine

class PomodoroTimer: ObservableObject {
    // MARK: - Published properties
    @Published var state: PomodoroState = .idle
    @Published var remainingSeconds: Int = 25 * 60
    @Published var totalSeconds: Int = 25 * 60
    @Published var isRunning: Bool = false
    @Published var completedPomodoros: Int = 0

    // MARK: - Settings
    @Published var workDuration: Int = 25
    @Published var shortBreakDuration: Int = 5
    @Published var longBreakDuration: Int = 15
    @Published var longBreakInterval: Int = 4
    @Published var enableSound: Bool = true
    @Published var enableNotification: Bool = true

    private var timer: AnyCancellable?
    private var cancellables = Set<AnyCancellable>()

    let statisticsStore = StatisticsStore()

    init() {
        loadSettings()
        statisticsStore.load()
        remainingSeconds = workDuration * 60
        totalSeconds = workDuration * 60

        // Re-apply when settings change
        $workDuration.sink { [weak self] d in
            guard let self, self.state == .idle else { return }
            self.remainingSeconds = d * 60
            self.totalSeconds = d * 60
        }.store(in: &cancellables)
    }

    // MARK: - Actions

    func start() {
        guard !isRunning else { return }
        if state == .idle {
            state = .work
            remainingSeconds = workDuration * 60
            totalSeconds = workDuration * 60
        }
        isRunning = true
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
    }

    func pause() {
        isRunning = false
        timer?.cancel()
        timer = nil
    }

    func toggle() {
        isRunning ? pause() : start()
    }

    func skip() {
        pause()
        handleCompletion()
    }

    func reset() {
        pause()
        state = .idle
        remainingSeconds = workDuration * 60
        totalSeconds = workDuration * 60
    }

    // MARK: - Internal

    private func tick() {
        guard remainingSeconds > 0 else {
            handleCompletion()
            return
        }
        remainingSeconds -= 1
    }

    private func handleCompletion() {
        let completedState = state

        if completedState == .work {
            completedPomodoros += 1
            statisticsStore.addPomodoro()

            if completedPomodoros % longBreakInterval == 0 {
                transition(to: .longBreak)
            } else {
                transition(to: .shortBreak)
            }
        } else {
            transition(to: .work)
        }

        // Notify
        if enableNotification {
            NotificationService.shared.sendTimerComplete(state: completedState)
        }
        if enableSound {
            SoundService.shared.playComplete()
        }

        // Auto-start next session
        start()
    }

    private func transition(to newState: PomodoroState) {
        state = newState
        isRunning = false
        timer?.cancel()
        timer = nil

        switch newState {
        case .work:
            remainingSeconds = workDuration * 60
            totalSeconds = workDuration * 60
        case .shortBreak:
            remainingSeconds = shortBreakDuration * 60
            totalSeconds = shortBreakDuration * 60
        case .longBreak:
            remainingSeconds = longBreakDuration * 60
            totalSeconds = longBreakDuration * 60
        case .idle:
            remainingSeconds = workDuration * 60
            totalSeconds = workDuration * 60
        }
    }

    // MARK: - Persistence

    func loadSettings() {
        let defaults = UserDefaults.standard
        workDuration = defaults.integer(forKey: "workDuration").nonZeroOrDefault(25)
        shortBreakDuration = defaults.integer(forKey: "shortBreakDuration").nonZeroOrDefault(5)
        longBreakDuration = defaults.integer(forKey: "longBreakDuration").nonZeroOrDefault(15)
        longBreakInterval = defaults.integer(forKey: "longBreakInterval").nonZeroOrDefault(4)
        enableSound = defaults.object(forKey: "enableSound") as? Bool ?? true
        enableNotification = defaults.object(forKey: "enableNotification") as? Bool ?? true
    }

    func saveSettings() {
        let defaults = UserDefaults.standard
        defaults.set(workDuration, forKey: "workDuration")
        defaults.set(shortBreakDuration, forKey: "shortBreakDuration")
        defaults.set(longBreakDuration, forKey: "longBreakDuration")
        defaults.set(longBreakInterval, forKey: "longBreakInterval")
        defaults.set(enableSound, forKey: "enableSound")
        defaults.set(enableNotification, forKey: "enableNotification")
    }
}

private extension Int {
    func nonZeroOrDefault(_ default: Int) -> Int {
        self == 0 ? `default` : self
    }
}
