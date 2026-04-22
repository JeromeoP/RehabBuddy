import SwiftUI
import WidgetKit

struct SmallWidgetView: View {
    let entry: RehabWidgetEntry

    private let bgColor = Color(red: 0.067, green: 0.067, blue: 0.067)

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.08), lineWidth: 8)

                Circle()
                    .trim(from: 0, to: entry.progress)
                    .stroke(Color.green, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .shadow(color: .green.opacity(0.35), radius: 8)
                    .rotationEffect(.degrees(-90))

                Text("\(Int(entry.progress * 100))%")
                    .font(.system(size: 28, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
            }
            .frame(width: 90, height: 90)

            if entry.streak > 0 {
                HStack(spacing: 2) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 9))
                    Text("\(entry.streak)")
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                }
                .foregroundStyle(.white.opacity(0.5))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .containerBackground(bgColor, for: .widget)
    }
}
