import WidgetKit

struct ExerciseSnapshot: Identifiable {
    let id: String
    let name: String
    let completedSets: Int
    let totalSets: Int

    var isComplete: Bool { completedSets >= totalSets }
    var fraction: Double {
        guard totalSets > 0 else { return 0 }
        return Double(completedSets) / Double(totalSets)
    }
}

struct RehabWidgetEntry: TimelineEntry {
    let date: Date
    let progress: Double
    let streak: Int
    let exercises: [ExerciseSnapshot]
    let lastUpdate: Date

    static var placeholder: RehabWidgetEntry {
        RehabWidgetEntry(
            date: Date(),
            progress: 0.65,
            streak: 5,
            exercises: [
                ExerciseSnapshot(id: "1", name: "Pendel", completedSets: 2, totalSets: 3),
                ExerciseSnapshot(id: "2", name: "Cirkulation", completedSets: 3, totalSets: 3),
                ExerciseSnapshot(id: "3", name: "Utåtrotation", completedSets: 1, totalSets: 3),
            ],
            lastUpdate: Date()
        )
    }

    static var empty: RehabWidgetEntry {
        RehabWidgetEntry(
            date: Date(),
            progress: 0,
            streak: 0,
            exercises: [],
            lastUpdate: Date()
        )
    }
}
