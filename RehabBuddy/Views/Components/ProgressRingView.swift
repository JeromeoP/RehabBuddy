import SwiftUI

struct ProgressRingView: View {
    let progress: Double

    @State private var glowIntensity: Double = 0.35

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.08), lineWidth: 16)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    Color.green,
                    style: StrokeStyle(lineWidth: 16, lineCap: .round)
                )
                .shadow(color: .green.opacity(glowIntensity), radius: 14)
                .rotationEffect(.degrees(-90))
                .animation(.spring(response: 0.6, dampingFraction: 0.7), value: progress)

            Text("\(Int(progress * 100))%")
                .font(.system(size: 56, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)
                .contentTransition(.numericText())
                .animation(.default, value: progress)
        }
        .frame(width: 200, height: 200)
        .onChange(of: progress >= 1.0) {
            if progress >= 1.0 {
                withAnimation(.easeInOut(duration: 0.5)) {
                    glowIntensity = 0.7
                } completion: {
                    withAnimation(.easeInOut(duration: 0.8)) {
                        glowIntensity = 0.35
                    }
                }
            }
        }
    }
}

#Preview {
    ZStack {
        Theme.background.ignoresSafeArea()
        ProgressRingView(progress: 0.65)
    }
}
