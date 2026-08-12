import Foundation

class StatisticsStore: ObservableObject {
    @Published var dailyData: [String: Int] = [:]

    private let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    var todayCount: Int {
        let key = dateFormatter.string(from: Date())
        return dailyData[key] ?? 0
    }

    var weekCount: Int {
        let calendar = Calendar.current
        var total = 0
        for dayOffset in 0..<7 {
            if let date = calendar.date(byAdding: .day, value: -dayOffset, to: Date()) {
                let key = dateFormatter.string(from: date)
                total += dailyData[key] ?? 0
            }
        }
        return total
    }

    var weekData: [(String, Int)] {
        let calendar = Calendar.current
        let dayFormatter = DateFormatter()
        dayFormatter.dateFormat = "EEE"

        var result: [(String, Int)] = []
        for dayOffset in (0..<7).reversed() {
            if let date = calendar.date(byAdding: .day, value: -dayOffset, to: Date()) {
                let key = dateFormatter.string(from: date)
                let label = dayFormatter.string(from: date)
                result.append((label, dailyData[key] ?? 0))
            }
        }
        return result
    }

    func addPomodoro() {
        let key = dateFormatter.string(from: Date())
        dailyData[key, default: 0] += 1
        save()
    }

    // MARK: - Persistence

    private let storageKey = "statisticsData"

    func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([String: Int].self, from: data)
        else {
            dailyData = [:]
            return
        }
        dailyData = decoded
    }

    func save() {
        guard let data = try? JSONEncoder().encode(dailyData) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }
}
