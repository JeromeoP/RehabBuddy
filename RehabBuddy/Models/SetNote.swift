import Foundation
import SwiftData

@Model
final class SetNote {
    var id: UUID = UUID()
    var setIndex: Int = 0
    var text: String = ""
    var timestamp: Date = Date()

    var exerciseLog: ExerciseLog?

    init(setIndex: Int, text: String) {
        self.id = UUID()
        self.setIndex = setIndex
        self.text = String(text.prefix(200))
        self.timestamp = Date()
    }
}
