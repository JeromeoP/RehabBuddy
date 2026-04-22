import SwiftUI
import SwiftData

struct ProgramListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Program.sortOrder) private var programs: [Program]
    @State private var isAddingProgram = false

    var body: some View {
        List {
            ForEach(programs) { program in
                NavigationLink {
                    ProgramSettingsView(program: program)
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: program.icon)
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .frame(width: 28)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(program.name)
                                .font(.body)

                            Text(String(localized: "programs.exerciseCount \((program.exercises ?? []).count)"))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .onDelete(perform: deletePrograms)
            .onMove(perform: movePrograms)
        }
        .navigationTitle(String(localized: "programs.title"))
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                EditButton()
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button(String(localized: "programs.add"), systemImage: "plus") {
                    isAddingProgram = true
                }
            }
        }
        .sheet(isPresented: $isAddingProgram) {
            AddProgramSheet()
        }
    }

    private func deletePrograms(offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(programs[index])
        }
        try? modelContext.save()
    }

    private func movePrograms(from source: IndexSet, to destination: Int) {
        var reordered = programs
        reordered.move(fromOffsets: source, toOffset: destination)
        for (index, program) in reordered.enumerated() {
            program.sortOrder = index
        }
        try? modelContext.save()
    }
}
