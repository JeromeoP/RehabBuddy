import Foundation
import SwiftData

@Model
final class Reaction {
    var id: UUID = UUID()
    var emoji: String = "👏"
    var label: String = ""
    var senderName: String = ""
    var timestamp: Date = Date()
    var isRead: Bool = false

    init(emoji: String = "👏", label: String = "", senderName: String = "") {
        self.id = UUID()
        self.emoji = emoji
        self.label = label
        self.senderName = senderName
        self.timestamp = Date()
        self.isRead = false
    }
}
