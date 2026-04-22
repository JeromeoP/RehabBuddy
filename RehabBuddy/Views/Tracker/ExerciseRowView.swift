import SwiftUI

struct ExerciseRowView: View {
    let exerciseLog: ExerciseLog
    let isReadOnly: Bool
    let onToggleSet: (Int) -> Void
    let onNoteTap: (Int) -> Void
    let onDayCompleted: () -> Void

    @State private var valueInputTarget: ValueInputTarget?

    private var exercise: ExerciseDefinition? { exerciseLog.exercise }
    private var setsPerDay: Int { exercise?.setsPerDay ?? 0 }
    private var isComplete: Bool { exerciseLog.completedSets >= setsPerDay && setsPerDay > 0 }
    private var trackingType: String { exercise?.trackingType ?? "sets" }
    private var hasValueTracking: Bool { trackingType == "time" || trackingType == "reps" }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(exercise?.name ?? "")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.white)

                Spacer()

                Text("\(exerciseLog.completedSets)/\(setsPerDay)")
                    .font(.system(size: 14, weight: .medium, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.4))
            }

            HStack(spacing: 12) {
                ForEach(0..<setsPerDay, id: \.self) { setIndex in
                    let isSetCompleted = setIndex < exerciseLog.completedSets
                    let setValue = exerciseLog.setValue(for: setIndex)

                    VStack(spacing: 4) {
                        SetDotView(
                            isCompleted: isSetCompleted,
                            hasNote: exerciseLog.note(for: setIndex) != nil,
                            onLongPress: { onNoteTap(setIndex) }
                        )
                        .onTapGesture {
                            guard !isReadOnly else { return }
                            if hasValueTracking && !isSetCompleted {
                                valueInputTarget = ValueInputTarget(setIndex: setIndex)
                            } else {
                                handleTap(setIndex: setIndex, wasCompleted: isSetCompleted)
                            }
                        }

                        if hasValueTracking, let val = setValue {
                            Text(trackingType == "time" ? "\(val)s" : "\(val)")
                                .font(.system(size: 10, weight: .medium, design: .monospaced))
                                .foregroundStyle(.white.opacity(0.3))
                        }
                    }
                }
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.05))
        .clipShape(.rect(cornerRadius: 16, style: .continuous))
        .opacity(isComplete ? 0.5 : 1.0)
        .animation(.easeOut(duration: 0.3), value: isComplete)
        .sheet(item: $valueInputTarget) { target in
            SetValueInputSheet(
                exerciseName: exercise?.name ?? "",
                setIndex: target.setIndex,
                trackingType: trackingType,
                targetValue: exercise?.targetValue ?? 0,
                existingValue: exerciseLog.setValue(for: target.setIndex) ?? 0,
                onSave: { value in
                    exerciseLog.setSetValue(value, for: target.setIndex)
                    handleTap(setIndex: target.setIndex, wasCompleted: false)
                }
            )
        }
    }

    private func handleTap(setIndex: Int, wasCompleted: Bool) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
            onToggleSet(setIndex)
        }

        if !wasCompleted {
            let newCompleted = min(setIndex + 1, setsPerDay)
            if newCompleted >= setsPerDay {
                HapticManager.exerciseCompleted()
            } else {
                HapticManager.setCompleted()
            }
        } else {
            HapticManager.setUnchecked()
        }
    }
}

private struct ValueInputTarget: Identifiable {
    let id = UUID()
    let setIndex: Int
}
