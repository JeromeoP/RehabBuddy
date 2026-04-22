import SwiftUI

struct ProgressHeaderView: View {
    let progress: Double
    let streak: Int
    let isToday: Bool

    var body: some View {
        VStack(spacing: 24) {
            ProgressRingView(progress: progress)

            if isToday && progress >= 1.0 {
                Text(String(localized: "tracker.complete"))
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Theme.accent)
                    .transition(.scale(scale: 0.9).combined(with: .opacity))
            }
        }
        .padding(.top, 16)
        .animation(.spring(response: 0.5, dampingFraction: 0.7), value: progress >= 1.0)
    }
}

#Preview {
    ZStack {
        Theme.background.ignoresSafeArea()
        ProgressHeaderView(progress: 0.75, streak: 5, isToday: true)
    }
}
