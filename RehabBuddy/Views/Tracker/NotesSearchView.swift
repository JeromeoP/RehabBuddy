import SwiftUI
import SwiftData

struct NotesSearchView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var searchText = ""
    @State private var results: [(date: Date, exerciseName: String, setIndex: Int, text: String)] = []
    @State private var dataService: RehabDataService?

    var body: some View {
        List {
            if results.isEmpty && !searchText.isEmpty {
                ContentUnavailableView.search(text: searchText)
            } else {
                ForEach(groupedByDate, id: \.date) { group in
                    Section(group.date.formatted(.dateTime.weekday(.wide).day().month(.wide))) {
                        ForEach(group.notes, id: \.text) { note in
                            VStack(alignment: .leading, spacing: 4) {
                                HStack(spacing: 4) {
                                    Text(note.exerciseName)
                                        .font(.subheadline.weight(.medium))
                                    Text("set \(note.setIndex + 1)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }

                                Text(note.text)
                                    .font(.callout)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 2)
                        }
                    }
                }
            }
        }
        .navigationTitle(String(localized: "notes.search.title"))
        .searchable(text: $searchText, prompt: String(localized: "notes.search.prompt"))
        .onChange(of: searchText) {
            performSearch()
        }
        .task {
            dataService = RehabDataService(modelContext: modelContext)
        }
    }

    private struct DateGroup {
        let date: Date
        let notes: [(exerciseName: String, setIndex: Int, text: String)]
    }

    private var groupedByDate: [DateGroup] {
        let grouped = Dictionary(grouping: results) { Calendar.current.startOfDay(for: $0.date) }
        return grouped
            .sorted { $0.key > $1.key }
            .map { DateGroup(date: $0.key, notes: $0.value.map { ($0.exerciseName, $0.setIndex, $0.text) }) }
    }

    private func performSearch() {
        guard !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            results = []
            return
        }
        results = dataService?.searchNotes(query: searchText) ?? []
    }
}
