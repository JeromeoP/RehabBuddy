import Foundation
import SwiftData

@Model
final class Program {
    var id: UUID = UUID()
    var name: String = ""
    var icon: String = "figure.walk"
    var sortOrder: Int = 0

    @Relationship(deleteRule: .cascade, inverse: \ExerciseDefinition.program)
    var exercises: [ExerciseDefinition]? = []

    @Relationship(deleteRule: .nullify, inverse: \DayLog.program)
    var dayLogs: [DayLog]? = []

    init(name: String, icon: String, sortOrder: Int) {
        self.id = UUID()
        self.name = name
        self.icon = icon
        self.sortOrder = sortOrder
    }
}
