import Foundation
import SwiftData

@Model
final class UserProfile {
    var id: UUID = UUID()
    var displayName: String = ""
    var streakDays: Int = 0
    var lastActiveDate: Date = Date()

    init(displayName: String = "") {
        self.id = UUID()
        self.displayName = displayName
        self.streakDays = 0
        self.lastActiveDate = Date()
    }
}
