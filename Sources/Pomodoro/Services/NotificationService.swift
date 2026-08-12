import UserNotifications

class NotificationService {
    static let shared = NotificationService()

    private var center: UNUserNotificationCenter? {
        // UNUserNotificationCenter crashes without a full app bundle
        guard Bundle.main.bundleIdentifier != nil else {
            print("NotificationService: no bundle identifier, skipping")
            return nil
        }
        return UNUserNotificationCenter.current()
    }

    func requestPermission() {
        center?.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("Notification permission error: \(error.localizedDescription)")
            }
            if granted {
                print("Notification permission granted.")
            }
        }
    }

    func sendTimerComplete(state: PomodoroState) {
        guard let center else { return }
        let content = UNMutableNotificationContent()

        switch state {
        case .work:
            content.title = "专注完成 🎉"
            content.body = "干得好！休息一下吧。"
        case .shortBreak:
            content.title = "短休息结束"
            content.body = "准备好了吗？继续专注吧。"
        case .longBreak:
            content.title = "长休息结束"
            content.body = "精力恢复了吗？开始工作吧。"
        case .idle:
            return
        }

        content.sound = .default

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )

        center.add(request) { error in
            if let error = error {
                print("Failed to deliver notification: \(error.localizedDescription)")
            }
        }
    }
}
