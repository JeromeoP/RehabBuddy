import WidgetKit
import SwiftUI

struct RehabBuddyWidget: Widget {
    let kind = "RehabBuddyWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: RehabWidgetTimelineProvider()) { entry in
            RehabBuddyWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("RehabBuddy")
        .description("Track your daily rehab progress at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

struct RehabBuddyWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    let entry: RehabWidgetEntry

    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(entry: entry)
        case .systemMedium:
            MediumWidgetView(entry: entry)
        case .systemLarge:
            LargeWidgetView(entry: entry)
        default:
            SmallWidgetView(entry: entry)
        }
    }
}

#Preview("Small", as: .systemSmall) {
    RehabBuddyWidget()
} timeline: {
    RehabWidgetEntry.placeholder
}

#Preview("Medium", as: .systemMedium) {
    RehabBuddyWidget()
} timeline: {
    RehabWidgetEntry.placeholder
}

#Preview("Large", as: .systemLarge) {
    RehabBuddyWidget()
} timeline: {
    RehabWidgetEntry.placeholder
}
