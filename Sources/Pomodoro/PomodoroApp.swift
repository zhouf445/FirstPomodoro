import SwiftUI
import AppKit

@main
struct PomodoroApp: App {
    @StateObject private var timer = PomodoroTimer()

    var body: some Scene {
        // Main window
        Window("番茄钟", id: "main") {
            ContentView()
                .environmentObject(timer)
                .onAppear {
                    NotificationService.shared.requestPermission()
                }
        }
        .windowStyle(.titleBar)
        .windowResizability(.contentSize)
        .defaultSize(width: 320, height: 440)

        // Menu bar
        MenuBarExtra {
            menuBarContent
        } label: {
            menuBarLabel
        }
    }

    // MARK: - Menu Bar

    @ViewBuilder
    private var menuBarLabel: some View {
        if timer.state == .idle {
            Text("🍅")
        } else {
            let minutes = timer.remainingSeconds / 60
            let seconds = timer.remainingSeconds % 60
            Text("\(timer.state.icon) \(String(format: "%02d:%02d", minutes, seconds))")
        }
    }

    @ViewBuilder
    private var menuBarContent: some View {
        // Status
        Text(timer.state.label)
            .font(.headline)

        if timer.isRunning {
            let minutes = timer.remainingSeconds / 60
            let seconds = timer.remainingSeconds % 60
            Text("剩余: \(String(format: "%02d:%02d", minutes, seconds))")
        }

        Divider()

        // Controls
        Button(timer.isRunning ? "暂停" : "开始") {
            timer.toggle()
        }
        .keyboardShortcut(.space, modifiers: [])

        if timer.state != .idle {
            Button("跳过") {
                timer.skip()
            }
            .keyboardShortcut(.rightArrow, modifiers: [.command])

            Button("重置") {
                timer.reset()
            }
        }

        Divider()

        // Stats summary
        Text("今日: \(timer.statisticsStore.todayCount) 🍅")
        Text("本周: \(timer.statisticsStore.weekCount) 🍅")

        Divider()

        // Quit
        Button("退出") {
            NSApplication.shared.terminate(nil)
        }
        .keyboardShortcut("q", modifiers: [.command])
    }
}

// MARK: - Window level helper

extension NSWindow {
    func toggleFloating() {
        level = level == .floating ? .normal : .floating
    }
}
