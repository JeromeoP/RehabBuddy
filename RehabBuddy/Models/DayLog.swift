import Foundation
import SwiftData

@Model
final class DayLog {
    var id: UUID = UUID()
    var date: Date = Date()

    var program: Program?

    @Relationship(deleteRule: .cascade, inverse: \ExerciseLog.dayLog)
    var exerciseLogs: [ExerciseLog]? = []

    init(date: Date) {
        self.id = UUID()
        self.date = Calendar.current.startOfDay(for: date)
    }

    var totalRequired: Int {
        exerciseLogs?.reduce(0) { $0 + ($1.exercise?.setsPerDay ?? 0) } ?? 0
    }

    var totalCompleted: Int {
        exerciseLogs?.reduce(0) { $0 + $1.completedSets } ?? 0
    }

    var isFullyComplete: Bool {
        totalRequired > 0 && totalCompleted >= totalRequired
    }

    var completionFraction: Double {
        guard totalRequired > 0 else { return 0 }
        return Double(totalCompleted) / Double(totalRequired)
    }
}
