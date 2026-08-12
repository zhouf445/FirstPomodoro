import SwiftUI

struct ContentView: View {
    @EnvironmentObject var timer: PomodoroTimer
    @State private var showSettings = false
    @State private var showStatistics = false
    @State private var isPinned = false

    var body: some View {
        VStack(spacing: 20) {
            // Title
            Text(timer.state.label)
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(stateColor)

            // Progress ring
            ZStack {
                // Background circle
                Circle()
                    .stroke(Color.gray.opacity(0.15), lineWidth: 12)

                // Progress arc
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        stateColor,
                        style: StrokeStyle(lineWidth: 12, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 1), value: progress)

                // Time display
                VStack(spacing: 4) {
                    Text(timeString)
                        .font(.system(size: 48, weight: .thin, design: .monospaced))
                        .foregroundColor(.primary)

                    Text(formattedTotalDuration)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .frame(width: 220, height: 220)

            // Session info
            HStack(spacing: 16) {
                Label("\(timer.completedPomodoros) 个番茄", systemImage: "checkmark.circle")
                    .font(.callout)
                    .foregroundColor(.secondary)

                if timer.state == .idle {
                    Label("\(timer.workDuration) 分钟工作", systemImage: "clock")
                        .font(.callout)
                        .foregroundColor(.secondary)
                }
            }

            // Control buttons
            HStack(spacing: 20) {
                // Skip button
                if timer.state != .idle {
                    Button(action: timer.skip) {
                        Image(systemName: "forward.end.fill")
                            .font(.title2)
                    }
                    .buttonStyle(.plain)
                    .foregroundColor(.secondary)
                    .keyboardShortcut(.rightArrow, modifiers: [.command])
                }

                // Main play/pause button
                Button(action: timer.toggle) {
                    Image(systemName: timer.isRunning ? "pause.circle.fill" : "play.circle.fill")
                        .font(.system(size: 56))
                }
                .buttonStyle(.plain)
                .foregroundColor(stateColor)
                .keyboardShortcut(.space, modifiers: [])

                // Reset button
                if timer.state != .idle {
                    Button(action: timer.reset) {
                        Image(systemName: "stop.circle")
                            .font(.title2)
                    }
                    .buttonStyle(.plain)
                    .foregroundColor(.secondary)
                    .keyboardShortcut(.delete, modifiers: [.command])
                }
            }
        }
        .padding(30)
        .frame(width: 320, height: 420)
        .toolbar {
            ToolbarItem(placement: .automatic) {
                Button(action: { showStatistics.toggle() }) {
                    Label("统计", systemImage: "chart.bar.fill")
                }
                .popover(isPresented: $showStatistics) {
                    StatisticsView()
                        .environmentObject(timer.statisticsStore)
                        .frame(width: 300, height: 260)
                }
            }
            ToolbarItem(placement: .automatic) {
                Button(action: {
                    isPinned.toggle()
                    if let window = NSApp.windows.first(where: { $0.identifier?.rawValue == "main" }) {
                        window.level = isPinned ? .floating : .normal
                    }
                }) {
                    Label("置顶", systemImage: isPinned ? "pin.fill" : "pin")
                }
            }
            ToolbarItem(placement: .automatic) {
                Button(action: { showSettings.toggle() }) {
                    Label("设置", systemImage: "gearshape.fill")
                }
                .popover(isPresented: $showSettings) {
                    SettingsView()
                        .environmentObject(timer)
                        .frame(width: 300, height: 320)
                }
            }
        }
    }

    // MARK: - Computed

    private var progress: Double {
        guard timer.totalSeconds > 0 else { return 0 }
        return Double(timer.totalSeconds - timer.remainingSeconds) / Double(timer.totalSeconds)
    }

    private var timeString: String {
        let minutes = timer.remainingSeconds / 60
        let seconds = timer.remainingSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private var formattedTotalDuration: String {
        let min = timer.totalSeconds / 60
        return "\(min) 分钟"
    }

    private var stateColor: Color {
        switch timer.state {
        case .idle: return .blue
        case .work: return .red
        case .shortBreak: return .green
        case .longBreak: return .teal
        }
    }
}
