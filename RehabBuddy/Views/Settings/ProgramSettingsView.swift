import SwiftUI
import SwiftData

struct ProgramSettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var program: Program
    @State private var isAddingExercise = false

    private var sortedExercises: [ExerciseDefinition] {
        (program.exercises ?? []).sorted { $0.sortOrder < $1.sortOrder }
    }

    var body: some View {
        List {
            Section {
                ForEach(sortedExercises) { exercise in
                    ExerciseSettingsRow(exercise: exercise)
                }
                .onDelete(perform: deleteExercises)
                .onMove(perform: moveExercises)
            } footer: {
                Text(String(localized: "settings.program.footer"))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle(program.name)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                EditButton()
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button(String(localized: "settings.program.add"), systemImage: "plus") {
                    isAddingExercise = true
                }
            }
        }
        .sheet(isPresented: $isAddingExercise) {
            AddExerciseSheet(program: program)
        }
    }

    private func deleteExercises(offsets: IndexSet) {
        let exercises = sortedExercises
        for index in offsets {
            modelContext.delete(exercises[index])
        }
        try? modelContext.save()
    }

    private func moveExercises(from source: IndexSet, to destination: Int) {
        var reordered = sortedExercises
        reordered.move(fromOffsets: source, toOffset: destination)
        for (index, exercise) in reordered.enumerated() {
            exercise.sortOrder = index
        }
        try? modelContext.save()
    }
}
