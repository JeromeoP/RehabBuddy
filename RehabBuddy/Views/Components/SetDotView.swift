import SwiftUI

struct SetDotView: View {
    let isCompleted: Bool
    let hasNote: Bool
    let onLongPress: () -> Void

    @State private var justTapped = false

    var body: some View {
        ZStack {
            if isCompleted {
                Circle()
                    .fill(Color.green)
                    .shadow(color: .green.opacity(0.4), radius: 8)
                    .overlay(
                        Image(systemName: "checkmark")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(.white)
                    )
            } else {
                Circle()
                    .fill(Color.white.opacity(0.06))
                    .overlay(
                        Circle()
                            .strokeBorder(Color.white.opacity(0.15), lineWidth: 1.5)
                    )
            }

            if isCompleted && hasNote {
                Circle()
                    .fill(.white)
                    .frame(width: 6, height: 6)
                    .offset(x: 15, y: 15)
            }
        }
        .frame(width: 40, height: 40)
        .scaleEffect(justTapped ? 1.25 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.5), value: justTapped)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isCompleted)
        .onLongPressGesture {
            guard isCompleted else { return }
            onLongPress()
        }
    }

    func triggerTap() {
        justTapped = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            withAnimation { justTapped = false }
        }
    }
}

#Preview {
    ZStack {
        Theme.background.ignoresSafeArea()
        HStack(spacing: 20) {
            SetDotView(isCompleted: false, hasNote: false, onLongPress: {})
            SetDotView(isCompleted: true, hasNote: false, onLongPress: {})
            SetDotView(isCompleted: true, hasNote: true, onLongPress: {})
        }
    }
}
