import SwiftUI

struct SettingsView: View {
    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink {
                        ProgramListView()
                    } label: {
                        Label(String(localized: "programs.title"), systemImage: "list.bullet")
                    }

                    NavigationLink {
                        RemindersSettingsView()
                    } label: {
                        Label(String(localized: "settings.reminders.title"), systemImage: "bell")
                    }
                }

                Section {
                    NavigationLink {
                        NotesSearchView()
                    } label: {
                        Label(String(localized: "settings.notes.search"), systemImage: "magnifyingglass")
                    }
                }

                Section {
                    NavigationLink {
                        SharingSettingsView()
                    } label: {
                        Label(String(localized: "settings.sharing.title"), systemImage: "person.2")
                    }
                }

                Section {
                    HStack {
                        Text(String(localized: "settings.version"))
                        Spacer()
                        Text("1.0")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle(String(localized: "settings.title"))
        }
    }
}

#Preview {
    SettingsView()
}
