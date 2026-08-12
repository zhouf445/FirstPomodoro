import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var timer: PomodoroTimer

    // Local state to avoid modifying published values on every keystroke
    @State private var workDuration: String = ""
    @State private var shortBreakDuration: String = ""
    @State private var longBreakDuration: String = ""
    @State private var longBreakInterval: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("设置")
                .font(.headline)

            // Durations
            Group {
                Text("时长（分钟）")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                HStack(spacing: 12) {
                    labeledField("工作", text: $workDuration)
                    labeledField("休息", text: $shortBreakDuration)
                    labeledField("长休", text: $longBreakDuration)
                }
            }

            Divider()

            Group {
                Text("长休息")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                labeledField("每 N 个番茄后", text: $longBreakInterval)
            }

            Divider()

            // Toggles
            Toggle("完成后播放提示音", isOn: $timer.enableSound)
            Toggle("完成后发送通知", isOn: $timer.enableNotification)

            HStack {
                Spacer()
                Button("应用") {
                    applySettings()
                }
                .keyboardShortcut(.return, modifiers: [.command])
            }
        }
        .padding()
        .onAppear {
            workDuration = String(timer.workDuration)
            shortBreakDuration = String(timer.shortBreakDuration)
            longBreakDuration = String(timer.longBreakDuration)
            longBreakInterval = String(timer.longBreakInterval)
        }
    }

    private func labeledField(_ label: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
            TextField("", text: text)
                .textFieldStyle(.roundedBorder)
                .frame(width: 70)
        }
    }

    private func applySettings() {
        if let v = Int(workDuration), v > 0 { timer.workDuration = v }
        if let v = Int(shortBreakDuration), v > 0 { timer.shortBreakDuration = v }
        if let v = Int(longBreakDuration), v > 0 { timer.longBreakDuration = v }
        if let v = Int(longBreakInterval), v > 0 { timer.longBreakInterval = v }
        timer.saveSettings()

        // If idle or just changed, update display
        if timer.state == .idle {
            timer.remainingSeconds = timer.workDuration * 60
            timer.totalSeconds = timer.workDuration * 60
        }
    }
}
