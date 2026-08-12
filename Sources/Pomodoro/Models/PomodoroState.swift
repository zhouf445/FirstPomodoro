import Foundation

enum PomodoroState: String, Codable {
    case idle
    case work
    case shortBreak
    case longBreak

    var label: String {
        switch self {
        case .idle: return "就绪"
        case .work: return "专注中"
        case .shortBreak: return "短休息"
        case .longBreak: return "长休息"
        }
    }

    var icon: String {
        switch self {
        case .idle: return "🍅"
        case .work: return "🔴"
        case .shortBreak: return "🟢"
        case .longBreak: return "🔵"
        }
    }
}
