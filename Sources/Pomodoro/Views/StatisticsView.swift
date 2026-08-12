import SwiftUI
import Charts

struct StatisticsView: View {
    @EnvironmentObject var store: StatisticsStore

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("统计")
                .font(.headline)

            // Summary cards
            HStack(spacing: 16) {
                StatCard(title: "今日", value: "\(store.todayCount)", color: .red)
                StatCard(title: "本周", value: "\(store.weekCount)", color: .blue)
            }

            // Bar chart
            if !store.weekData.isEmpty {
                Chart {
                    ForEach(store.weekData, id: \.0) { (day, count) in
                        BarMark(
                            x: .value("日期", day),
                            y: .value("数量", count)
                        )
                        .foregroundStyle(Color.red.opacity(0.7))
                        .cornerRadius(4)
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .automatic) { _ in
                        AxisValueLabel()
                    }
                }
                .chartYAxis {
                    AxisMarks {
                        let _ = AxisValueLabel()
                    }
                }
                .frame(height: 120)
            }
        }
        .padding()
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(color)
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(color.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
