import SwiftUI

struct HeatmapView: View {
    let completionData: [Date: Double]

    private let columns = 12
    private let rows = 7
    private let cellSize: CGFloat = 14
    private let cellSpacing: CGFloat = 3

    private var grid: [[HeatmapCell]] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let totalDays = columns * rows

        guard let startDate = calendar.date(byAdding: .day, value: -(totalDays - 1), to: today) else {
            return []
        }

        let weekdayOfStart = calendar.component(.weekday, from: startDate)
        let offset = weekdayOfStart - calendar.firstWeekday
        let adjustedOffset = offset >= 0 ? offset : offset + 7

        var result: [[HeatmapCell]] = Array(repeating: [], count: columns)

        for dayIndex in 0..<totalDays {
            guard let date = calendar.date(byAdding: .day, value: dayIndex, to: startDate) else { continue }
            let col = (dayIndex + adjustedOffset) / rows
            guard col < columns else { continue }

            let completion = completionData[calendar.startOfDay(for: date)]
            let isToday = calendar.isDateInToday(date)
            result[col].append(HeatmapCell(date: date, completion: completion, isToday: isToday))
        }

        return result
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(String(localized: "stats.heatmap.title"))
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white.opacity(0.5))

            HStack(spacing: cellSpacing) {
                ForEach(0..<grid.count, id: \.self) { col in
                    VStack(spacing: cellSpacing) {
                        ForEach(0..<grid[col].count, id: \.self) { row in
                            let cell = grid[col][row]
                            RoundedRectangle(cornerRadius: 3, style: .continuous)
                                .fill(cellColor(for: cell))
                                .frame(width: cellSize, height: cellSize)
                                .overlay {
                                    if cell.isToday {
                                        RoundedRectangle(cornerRadius: 3, style: .continuous)
                                            .strokeBorder(Color.white.opacity(0.3), lineWidth: 1)
                                    }
                                }
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity)

            HStack(spacing: 4) {
                Text(String(localized: "stats.heatmap.less"))
                    .font(.system(size: 9))
                    .foregroundStyle(.white.opacity(0.25))

                ForEach([0.0, 0.25, 0.5, 0.75, 1.0], id: \.self) { level in
                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .fill(colorForLevel(level))
                        .frame(width: 10, height: 10)
                }

                Text(String(localized: "stats.heatmap.more"))
                    .font(.system(size: 9))
                    .foregroundStyle(.white.opacity(0.25))
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(16)
        .background(Color.white.opacity(0.05))
        .clipShape(.rect(cornerRadius: 16, style: .continuous))
    }

    private func cellColor(for cell: HeatmapCell) -> Color {
        guard let completion = cell.completion else {
            return Theme.dotEmpty
        }
        return colorForLevel(completion)
    }

    private func colorForLevel(_ level: Double) -> Color {
        if level <= 0 {
            return Theme.dotEmpty
        } else if level < 0.5 {
            return Color.white.opacity(0.1)
        } else if level < 1.0 {
            return Color.white.opacity(0.2)
        } else {
            return Theme.dotCompleted
        }
    }
}

private struct HeatmapCell {
    let date: Date
    let completion: Double?
    let isToday: Bool
}
