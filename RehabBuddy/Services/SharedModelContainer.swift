import Foundation
import SwiftData

enum SharedModelContainer {
    static let appGroupID = "group.Jerome.RehabBuddy"

    static let schema = Schema([
        Program.self,
        ExerciseDefinition.self,
        DayLog.self,
        ExerciseLog.self,
        SetNote.self,
        Reaction.self,
        UserProfile.self,
    ])

    static var sharedStoreURL: URL {
        let container = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: appGroupID
        )
        return (container ?? FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!)
            .appending(path: "RehabBuddy.store")
    }

    static func makeConfiguration(readOnly: Bool = false) -> ModelConfiguration {
        ModelConfiguration(
            schema: schema,
            url: sharedStoreURL,
            allowsSave: !readOnly,
            cloudKitDatabase: .automatic
        )
    }

    static func makeContainer(readOnly: Bool = false) throws -> ModelContainer {
        try ModelContainer(for: schema, configurations: [makeConfiguration(readOnly: readOnly)])
    }
}
