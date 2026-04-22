import Foundation
import SwiftData

@Observable
final class RehabDataService {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    // MARK: - Seed & Migration

    func seedDefaultExercises() {
        let programDescriptor = FetchDescriptor<Program>()
        let programCount = (try? modelContext.fetchCount(programDescriptor)) ?? 0

        if programCount == 0 {
            let program = Program(name: "Rehab", icon: "figure.walk", sortOrder: 0)
            modelContext.insert(program)

            let exerciseDescriptor = FetchDescriptor<ExerciseDefinition>()
            let orphanExercises = (try? modelContext.fetch(exerciseDescriptor)) ?? []

            if orphanExercises.isEmpty {
                let defaults: [(String, String, Int)] = [
                    ("Pendel", "arrow.down.left.and.arrow.up.right", 3),
                    ("Cirkulation", "arrow.trianglehead.2.clockwise", 3),
                    ("Utåtrotation", "arrow.up.right", 3),
                    ("Flexion", "arrow.up", 3),
                    ("Isometrisk", "figure.strengthtraining.traditional", 3),
                ]

                for (index, exercise) in defaults.enumerated() {
                    let definition = ExerciseDefinition(
                        name: exercise.0,
                        icon: exercise.1,
                        setsPerDay: exercise.2,
                        sortOrder: index
                    )
                    definition.program = program
                    modelContext.insert(definition)
                }
            } else {
                for exercise in orphanExercises where exercise.program == nil {
                    exercise.program = program
                }
            }

            try? modelContext.save()
        }
    }

    func allPrograms() -> [Program] {
        let descriptor = FetchDescriptor<Program>(sortBy: [SortDescriptor(\.sortOrder)])
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    // MARK: - DayLog (program-aware)

    func todayLog(for program: Program) -> DayLog? {
        let startOfDay = Calendar.current.startOfDay(for: Date())
        let programID = program.id
        var descriptor = FetchDescriptor<DayLog>(
            predicate: #Predicate { $0.date == startOfDay }
        )
        descriptor.fetchLimit = 0
        let logs = (try? modelContext.fetch(descriptor)) ?? []
        return logs.first { $0.program?.id == programID }
    }

    func ensureTodayLog(for program: Program) -> DayLog {
        if let existing = todayLog(for: program) {
            return existing
        }

        let dayLog = DayLog(date: Date())
        dayLog.program = program
        modelContext.insert(dayLog)

        let exercises = (program.exercises ?? []).sorted { $0.sortOrder < $1.sortOrder }

        for exercise in exercises {
            let log = ExerciseLog()
            log.dayLog = dayLog
            log.exercise = exercise
            modelContext.insert(log)
        }

        try? modelContext.save()
        return dayLog
    }

    func syncTodayLog(for program: Program) {
        let dayLog = ensureTodayLog(for: program)
        let currentExercises = (program.exercises ?? []).sorted { $0.sortOrder < $1.sortOrder }
        let existingLogs = dayLog.exerciseLogs ?? []

        let loggedExerciseIDs = Set(existingLogs.compactMap { $0.exercise?.id })
        let currentExerciseIDs = Set(currentExercises.map(\.id))

        for exercise in currentExercises where !loggedExerciseIDs.contains(exercise.id) {
            let log = ExerciseLog()
            log.dayLog = dayLog
            log.exercise = exercise
            modelContext.insert(log)
        }

        for log in existingLogs where log.exercise == nil || !currentExerciseIDs.contains(log.exercise!.id) {
            let hasProgress = log.completedSets > 0
            let hasNotes = !(log.notes ?? []).isEmpty
            if !hasProgress && !hasNotes {
                modelContext.delete(log)
            }
        }

        try? modelContext.save()
    }

    func dayLog(for date: Date, program: Program) -> DayLog? {
        let startOfDay = Calendar.current.startOfDay(for: date)
        let programID = program.id
        var descriptor = FetchDescriptor<DayLog>(
            predicate: #Predicate { $0.date == startOfDay }
        )
        descriptor.fetchLimit = 0
        let logs = (try? modelContext.fetch(descriptor)) ?? []
        return logs.first { $0.program?.id == programID }
    }

    func dayLogs(for date: Date) -> [DayLog] {
        let startOfDay = Calendar.current.startOfDay(for: date)
        let descriptor = FetchDescriptor<DayLog>(
            predicate: #Predicate { $0.date == startOfDay }
        )
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    // MARK: - Streak

    func currentStreak(for program: Program) -> Int {
        let calendar = Calendar.current
        var streak = 0
        var checkDate = calendar.startOfDay(for: Date())

        if let today = dayLog(for: checkDate, program: program), today.isFullyComplete {
            streak = 1
            checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate) ?? checkDate
        } else {
            checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate) ?? checkDate
        }

        while true {
            guard let log = dayLog(for: checkDate, program: program), log.isFullyComplete else { break }
            streak += 1
            checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate) ?? checkDate
        }

        return streak
    }

    func longestStreak(for program: Program) -> Int {
        let descriptor = FetchDescriptor<DayLog>(sortBy: [SortDescriptor(\.date)])
        let allLogs = (try? modelContext.fetch(descriptor)) ?? []
        let programLogs = allLogs
            .filter { $0.program?.id == program.id }
            .sorted { $0.date < $1.date }

        var longest = 0
        var current = 0
        var lastDate: Date?

        for log in programLogs {
            guard log.isFullyComplete else {
                longest = max(longest, current)
                current = 0
                lastDate = nil
                continue
            }

            if let last = lastDate {
                let daysBetween = Calendar.current.dateComponents([.day], from: last, to: log.date).day ?? 0
                if daysBetween == 1 {
                    current += 1
                } else {
                    longest = max(longest, current)
                    current = 1
                }
            } else {
                current = 1
            }
            lastDate = log.date
        }
        return max(longest, current)
    }

    func remainingSetsToday(for program: Program) -> Int {
        guard let today = todayLog(for: program) else { return 0 }
        return max(0, today.totalRequired - today.totalCompleted)
    }

    // MARK: - Stats

    func completionMap(for program: Program, days: Int) -> [Date: Double] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        var result: [Date: Double] = [:]

        for offset in 0..<days {
            guard let date = calendar.date(byAdding: .day, value: -offset, to: today) else { continue }
            if let log = dayLog(for: date, program: program) {
                result[date] = log.completionFraction
            }
        }
        return result
    }

    struct WeeklyVolume {
        var totalSets: Int = 0
        var totalTime: Int = 0
        var totalReps: Int = 0
    }

    func weeklyVolume(for program: Program, weeksAgo: Int = 0) -> WeeklyVolume {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        guard let weekStart = calendar.date(byAdding: .weekOfYear, value: -weeksAgo, to: today),
              let rangeStart = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: weekStart))
        else { return WeeklyVolume() }

        guard let rangeEnd = calendar.date(byAdding: .day, value: 7, to: rangeStart) else { return WeeklyVolume() }

        var volume = WeeklyVolume()

        for dayOffset in 0..<7 {
            guard let date = calendar.date(byAdding: .day, value: dayOffset, to: rangeStart),
                  date < rangeEnd else { continue }
            guard let log = dayLog(for: date, program: program) else { continue }

            for exerciseLog in log.exerciseLogs ?? [] {
                volume.totalSets += exerciseLog.completedSets
                let trackingType = exerciseLog.exercise?.trackingType ?? "sets"
                if trackingType == "time" {
                    volume.totalTime += exerciseLog.totalVolume
                } else if trackingType == "reps" {
                    volume.totalReps += exerciseLog.totalVolume
                }
            }
        }

        return volume
    }

    // MARK: - Notes

    func searchNotes(query: String) -> [(date: Date, exerciseName: String, setIndex: Int, text: String)] {
        let descriptor = FetchDescriptor<SetNote>(
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        )
        guard let allNotes = try? modelContext.fetch(descriptor) else { return [] }

        let lowered = query.lowercased()
        return allNotes
            .filter { $0.text.lowercased().contains(lowered) }
            .map { note in
                (
                    date: note.exerciseLog?.dayLog?.date ?? Date(),
                    exerciseName: note.exerciseLog?.exercise?.name ?? "",
                    setIndex: note.setIndex,
                    text: note.text
                )
            }
    }
}
