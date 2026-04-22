import Foundation
import SwiftData

@Model
final class ExerciseDefinition {
    var id: UUID = UUID()
    var name: String = ""
    var icon: String = "figure.walk"
    var setsPerDay: Int = 3
    var sortOrder: Int = 0
    var trackingType: String = "sets"
    var targetValue: Int = 0

    var program: Program?

    @Relationship(deleteRule: .cascade, inverse: \ExerciseLog.exercise)
    var exerciseLogs: [ExerciseLog]? = []

    init(name: String, icon: String, setsPerDay: Int, sortOrder: Int, trackingType: String = "sets", targetValue: Int = 0) {
        self.id = UUID()
        self.name = name
        self.icon = icon
        self.setsPerDay = setsPerDay
        self.sortOrder = sortOrder
        self.trackingType = trackingType
        self.targetValue = targetValue
    }
}
