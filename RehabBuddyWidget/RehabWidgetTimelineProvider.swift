import WidgetKit
import SwiftData
import Foundation

struct RehabWidgetTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> RehabWidgetEntry {
        .placeholder
    }

    func getSnapshot(in context: Context, completion: @escaping (RehabWidgetEntry) -> Void) {
        completion(fetchEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<RehabWidgetEntry>) -> Void) {
        let entry = fetchEntry()
        let nextMidnight = Calendar.current.startOfDay(
            for: Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()
        )
        let timeline = Timeline(entries: [entry], policy: .after(nextMidnight))
        completion(timeline)
    }

    private func fetchEntry() -> RehabWidgetEntry {
        guard let container = try? SharedModelContainer.makeContainer(readOnly: true) else {
            return .empty
        }
        let context = ModelContext(container)

        let startOfDay = Calendar.current.startOfDay(for: Date())
        var dayDescriptor = FetchDescriptor<DayLog>(
            predicate: #Predicate { $0.date == startOfDay }
        )
        dayDescriptor.fetchLimit = 1

        guard let dayLog = try? context.fetch(dayDescriptor).first else {
            return RehabWidgetEntry(
                date: Date(),
                progress: 0,
                streak: calculateStreak(context: context),
                exercises: [],
                lastUpdate: Date()
            )
        }

        let logs = (dayLog.exerciseLogs ?? [])
            .sorted { ($0.exercise?.sortOrder ?? 0) < ($1.exercise?.sortOrder ?? 0) }

        let exercises = logs.map { log in
            ExerciseSnapshot(
                id: log.id.uuidString,
                name: log.exercise?.name ?? "",
                completedSets: log.completedSets,
                totalSets: log.exercise?.setsPerDay ?? 0
            )
        }

        return RehabWidgetEntry(
            date: Date(),
            progress: dayLog.completionFraction,
            streak: calculateStreak(context: context),
            exercises: exercises,
            lastUpdate: Date()
        )
    }

    private func calculateStreak(context: ModelContext) -> Int {
        let calendar = Calendar.current
        var streak = 0
        var checkDate = calendar.startOfDay(for: Date())

        func dayLog(for date: Date) -> DayLog? {
            var descriptor = FetchDescriptor<DayLog>(
                predicate: #Predicate { $0.date == date }
            )
            descriptor.fetchLimit = 1
            return try? context.fetch(descriptor).first
        }

        if let today = dayLog(for: checkDate), today.isFullyComplete {
            streak = 1
            checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate) ?? checkDate
        } else {
            checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate) ?? checkDate
        }

        while true {
            guard let log = dayLog(for: checkDate), log.isFullyComplete else { break }
            streak += 1
            checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate) ?? checkDate
        }

        return streak
    }
}
