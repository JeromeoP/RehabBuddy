import SwiftUI

struct SetValueInputSheet: View {
    let exerciseName: String
    let setIndex: Int
    let trackingType: String
    let targetValue: Int
    let existingValue: Int
    let onSave: (Int) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var value: Int

    init(exerciseName: String, setIndex: Int, trackingType: String, targetValue: Int, existingValue: Int, onSave: @escaping (Int) -> Void) {
        self.exerciseName = exerciseName
        self.setIndex = setIndex
        self.trackingType = trackingType
        self.targetValue = targetValue
        self.existingValue = existingValue
        self.onSave = onSave
        self._value = State(initialValue: existingValue > 0 ? existingValue : targetValue)
    }

    private var isTime: Bool { trackingType == "time" }
    private var unit: String { isTime ? "s" : String(localized: "tracking.reps.short") }

    var body: some View {
        NavigationStack {
            VStack(spacing: 32) {
                Text("\(exerciseName) — set \(setIndex + 1)")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.white.opacity(0.5))

                Text("\(value)\(unit)")
                    .font(.system(size: 56, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .contentTransition(.numericText())

                HStack(spacing: 24) {
                    stepButton(systemName: "minus.circle.fill", delta: isTime ? -5 : -1)
                    stepButton(systemName: "plus.circle.fill", delta: isTime ? 5 : 1)
                }

                if targetValue > 0 {
                    Text(String(localized: "tracking.target \(targetValue)\(unit)"))
                        .font(.system(size: 13))
                        .foregroundStyle(.white.opacity(0.3))
                }

                Spacer()
            }
            .padding(.top, 32)
            .frame(maxWidth: .infinity)
            .background(Theme.background.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "general.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "general.save")) {
                        onSave(value)
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }

    private func stepButton(systemName: String, delta: Int) -> some View {
        Button {
            let newVal = max(isTime ? 5 : 1, value + delta)
            withAnimation(.spring(response: 0.2, dampingFraction: 0.7)) {
                value = newVal
            }
            HapticManager.setCompleted()
        } label: {
            Image(systemName: systemName)
                .font(.system(size: 44))
                .foregroundStyle(.white.opacity(0.6))
        }
    }
}
