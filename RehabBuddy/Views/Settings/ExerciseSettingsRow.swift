import SwiftUI

struct ExerciseSettingsRow: View {
    @Bindable var exercise: ExerciseDefinition

    private var trackingLabel: String {
        switch exercise.trackingType {
        case "time":
            String(localized: "tracking.time")
        case "reps":
            String(localized: "tracking.reps")
        default:
            String(localized: "tracking.sets")
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: exercise.icon)
                .font(.body)
                .foregroundStyle(.secondary)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 2) {
                TextField(String(localized: "settings.exercise.name"), text: $exercise.name)
                    .font(.body)

                HStack {
                    Text(String(localized: "settings.exercise.sets"))
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Stepper(
                        "\(exercise.setsPerDay)",
                        value: $exercise.setsPerDay,
                        in: 1...10
                    )
                    .font(.caption.monospacedDigit())
                }

                Text(trackingLabel)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
    }
}
