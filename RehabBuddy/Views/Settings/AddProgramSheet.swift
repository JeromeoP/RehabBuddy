import SwiftUI
import SwiftData

struct AddProgramSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Program.sortOrder) private var existing: [Program]

    @State private var name = ""
    @State private var selectedIcon = "figure.walk"

    private let iconOptions = [
        "figure.walk",
        "figure.run",
        "figure.strengthtraining.traditional",
        "figure.flexibility",
        "figure.cooldown",
        "hand.raised",
        "knee",
        "shoulder.fill",
        "heart",
        "bolt",
        "star",
        "flame",
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(String(localized: "programs.name"), text: $name)
                }

                Section(String(localized: "settings.exercise.icon")) {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 16) {
                        ForEach(iconOptions, id: \.self) { icon in
                            Button(icon, systemImage: icon) {
                                selectedIcon = icon
                            }
                            .labelStyle(.iconOnly)
                            .font(.title3)
                            .foregroundStyle(selectedIcon == icon ? Color(.systemGreen) : .secondary)
                            .frame(width: 44, height: 44)
                            .background {
                                if selectedIcon == icon {
                                    Circle()
                                        .fill(Color(.systemGreen).opacity(0.15))
                                }
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle(String(localized: "programs.add"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "general.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "general.save"), action: save)
                        .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }

    private func save() {
        let program = Program(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            icon: selectedIcon,
            sortOrder: existing.count
        )
        modelContext.insert(program)
        try? modelContext.save()
        dismiss()
    }
}
