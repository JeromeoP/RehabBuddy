import SwiftUI
import SwiftData

struct WeekStripView: View {
    let selectedDate: Date
    let onSelectDate: (Date) -> Void

    @Query private var dayLogs: [DayLog]

    private let calendar = Calendar.current
    private let days: [Date]

    init(selectedDate: Date, onSelectDate: @escaping (Date) -> Void) {
        self.selectedDate = selectedDate
        self.onSelectDate = onSelectDate
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        self.days = (-6...0).compactMap { cal.date(byAdding: .day, value: $0, to: today) }
    }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(days, id: \.self) { date in
                let isToday = calendar.isDateInToday(date)
                let isSelected = calendar.isDate(date, inSameDayAs: selectedDate)

                WeekDayCell(
                    date: date,
                    isSelected: isSelected,
                    isToday: isToday,
                    completion: completionState(for: date)
                )
                .contentShape(.rect)
                .onTapGesture {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        onSelectDate(date)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 16)
    }

    private func completionState(for date: Date) -> CompletionState {
        let startOfDay = calendar.startOfDay(for: date)
        guard let log = dayLogs.first(where: { calendar.isDate($0.date, inSameDayAs: startOfDay) }) else {
            return .none
        }
        return log.isFullyComplete ? .complete : .partial
    }
}

enum CompletionState {
    case none, partial, complete
}

struct WeekDayCell: View {
    let date: Date
    let isSelected: Bool
    let isToday: Bool
    let completion: CompletionState

    var body: some View {
        VStack(spacing: 6) {
            Text(date, format: .dateTime.weekday(.abbreviated))
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(isToday ? .white : .white.opacity(0.3))

            Text(date, format: .dateTime.day())
                .font(.system(size: 17, weight: isToday ? .bold : .regular))
                .foregroundStyle(isToday ? .white : .white.opacity(0.5))

            Circle()
                .fill(dotColor)
                .frame(width: 6, height: 6)
                .opacity(completion == .none ? 0 : 1)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 10)
        .background {
            if isToday {
                Capsule()
                    .fill(Color.white.opacity(0.12))
            } else if isSelected {
                Capsule()
                    .fill(Color.white.opacity(0.06))
            }
        }
    }

    private var dotColor: Color {
        switch completion {
        case .complete: Color.green
        case .partial: .white.opacity(0.3)
        case .none: .clear
        }
    }
}
