import SwiftUI
import SwiftData

struct AddExerciseSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    let program: Program

    @State private var name = ""
    @State private var setsPerDay = 3
    @State private var selectedIcon = "figure.walk"
    @State private var trackingType = "sets"
    @State private var targetValue = 30

    private let iconOptions = [
        "figure.walk",
        "figure.run",
        "figure.strengthtraining.traditional",
        "figure.flexibility",
        "figure.cooldown",
        "arrow.up",
        "arrow.up.right",
        "arrow.down.left.and.arrow.up.right",
        "arrow.trianglehead.2.clockwise",
        "hand.raised",
        "heart",
        "bolt",
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(String(localized: "settings.exercise.name"), text: $name)

                    Stepper(
                        String(localized: "settings.exercise.setsCount \(setsPerDay)"),
                        value: $setsPerDay,
                        in: 1...10
                    )
                }

                Section(String(localized: "tracking.type")) {
                    Picker(String(localized: "tracking.type"), selection: $trackingType) {
                        Text(String(localized: "tracking.sets")).tag("sets")
                        Text(String(localized: "tracking.time")).tag("time")
                        Text(String(localized: "tracking.reps")).tag("reps")
                    }
                    .pickerStyle(.segmented)

                    if trackingType == "time" {
                        Stepper(
                            String(localized: "tracking.target.seconds \(targetValue)"),
                            value: $targetValue,
                            in: 5...300,
                            step: 5
                        )
                    } else if trackingType == "reps" {
                        Stepper(
                            String(localized: "tracking.target.reps \(targetValue)"),
                            value: $targetValue,
                            in: 1...100
                        )
                    }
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
            .navigationTitle(String(localized: "settings.exercise.add"))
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
        let exercise = ExerciseDefinition(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            icon: selectedIcon,
            setsPerDay: setsPerDay,
            sortOrder: (program.exercises ?? []).count,
            trackingType: trackingType,
            targetValue: trackingType == "sets" ? 0 : targetValue
        )
        exercise.program = program
        modelContext.insert(exercise)
        try? modelContext.save()
        dismiss()
    }
}
