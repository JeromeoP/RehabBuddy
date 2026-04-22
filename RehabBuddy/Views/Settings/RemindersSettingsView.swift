import SwiftUI

struct RemindersSettingsView: View {
    @AppStorage("remindersEnabled") private var remindersEnabled = false
    @AppStorage("reminderTimesData") private var reminderTimesData: Data = {
        let defaults: [ReminderTime] = [
            ReminderTime(hour: 8, minute: 0),
            ReminderTime(hour: 12, minute: 0),
            ReminderTime(hour: 18, minute: 0)
        ]
        return (try? JSONEncoder().encode(defaults)) ?? Data()
    }()

    @State private var reminderTimes: [ReminderTime] = []
    @State private var permissionGranted = false

    var body: some View {
        List {
            Section {
                Toggle(String(localized: "settings.reminders.enable"), isOn: $remindersEnabled)
                    .onChange(of: remindersEnabled) {
                        if remindersEnabled {
                            requestPermission()
                        }
                    }
            }

            if remindersEnabled {
                Section(String(localized: "settings.reminders.times")) {
                    ForEach($reminderTimes) { $time in
                        DatePicker(
                            String(localized: "settings.reminders.time"),
                            selection: $time.date,
                            displayedComponents: .hourAndMinute
                        )
                    }
                    .onDelete(perform: deleteTime)

                    Button(String(localized: "settings.reminders.addTime"), systemImage: "plus", action: addTime)
                }
            }
        }
        .navigationTitle(String(localized: "settings.reminders.title"))
        .task {
            loadTimes()
        }
        .onChange(of: reminderTimes) {
            saveTimes()
        }
    }

    private func requestPermission() {
        Task {
            permissionGranted = await NotificationService.requestPermission()
            if !permissionGranted {
                remindersEnabled = false
            }
        }
    }

    private func addTime() {
        reminderTimes.append(ReminderTime(hour: 9, minute: 0))
    }

    private func deleteTime(offsets: IndexSet) {
        reminderTimes.remove(atOffsets: offsets)
    }

    private func loadTimes() {
        if let decoded = try? JSONDecoder().decode([ReminderTime].self, from: reminderTimesData) {
            reminderTimes = decoded
        }
    }

    private func saveTimes() {
        if let encoded = try? JSONEncoder().encode(reminderTimes) {
            reminderTimesData = encoded
        }
    }
}

struct ReminderTime: Identifiable, Codable, Equatable {
    let id: UUID
    var hour: Int
    var minute: Int

    init(hour: Int, minute: Int) {
        self.id = UUID()
        self.hour = hour
        self.minute = minute
    }

    var date: Date {
        get {
            var components = DateComponents()
            components.hour = hour
            components.minute = minute
            return Calendar.current.date(from: components) ?? Date()
        }
        set {
            let components = Calendar.current.dateComponents([.hour, .minute], from: newValue)
            hour = components.hour ?? 0
            minute = components.minute ?? 0
        }
    }
}
