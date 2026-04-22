import SwiftUI

struct SetNoteSheet: View {
    let exerciseName: String
    let setIndex: Int
    let existingText: String
    let onSave: (String) -> Void
    let onDelete: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var text: String

    init(exerciseName: String, setIndex: Int, existingText: String, onSave: @escaping (String) -> Void, onDelete: @escaping () -> Void) {
        self.exerciseName = exerciseName
        self.setIndex = setIndex
        self.existingText = existingText
        self.onSave = onSave
        self.onDelete = onDelete
        self._text = State(initialValue: existingText)
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Text("\(exerciseName) — set \(setIndex + 1)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                TextField(
                    String(localized: "note.placeholder"),
                    text: $text,
                    axis: .vertical
                )
                .lineLimit(4...)
                .textFieldStyle(.plain)
                .font(.body)

                Text("\(text.count)/200")
                    .font(.caption)
                    .foregroundStyle(text.count > 200 ? Color.red : Color.gray.opacity(0.4))
                    .frame(maxWidth: .infinity, alignment: .trailing)

                Spacer()
            }
            .padding()
            .navigationTitle(String(localized: "note.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "general.cancel")) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "general.save")) {
                        onSave(String(text.prefix(200)))
                        dismiss()
                    }
                    .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                if !existingText.isEmpty {
                    ToolbarItem(placement: .bottomBar) {
                        Button(String(localized: "general.delete"), role: .destructive) {
                            onDelete()
                            dismiss()
                        }
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }
}
