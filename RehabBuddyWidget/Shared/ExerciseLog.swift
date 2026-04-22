import Foundation
import SwiftData

@Model
final class ExerciseLog {
    var id: UUID = UUID()
    var completedSets: Int = 0
    var setValues: [Int] = []

    var dayLog: DayLog?
    var exercise: ExerciseDefinition?

    @Relationship(deleteRule: .cascade, inverse: \SetNote.exerciseLog)
    var notes: [SetNote]? = []

    init(completedSets: Int = 0) {
        self.id = UUID()
        self.completedSets = completedSets
        self.setValues = []
    }

    func note(for setIndex: Int) -> SetNote? {
        notes?.first { $0.setIndex == setIndex }
    }

    func setValue(for setIndex: Int) -> Int? {
        guard setIndex < setValues.count else { return nil }
        let val = setValues[setIndex]
        return val > 0 ? val : nil
    }

    func setSetValue(_ value: Int, for setIndex: Int) {
        while setValues.count <= setIndex {
            setValues.append(0)
        }
        setValues[setIndex] = value
    }

    var totalVolume: Int {
        setValues.reduce(0, +)
    }
}
