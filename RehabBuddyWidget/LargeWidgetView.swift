import SwiftUI
import WidgetKit

struct LargeWidgetView: View {
    let entry: RehabWidgetEntry

    private let bgColor = Color(red: 0.067, green: 0.067, blue: 0.067)
    private let surfaceColor = Color.white.opacity(0.05)

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.08), lineWidth: 10)

                Circle()
                    .trim(from: 0, to: entry.progress)
                    .stroke(Color.green, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .shadow(color: .green.opacity(0.35), radius: 10)
                    .rotationEffect(.degrees(-90))

                Text("\(Int(entry.progress * 100))%")
                    .font(.system(size: 36, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
            }
            .frame(width: 100, height: 100)

            if entry.streak > 0 {
                HStack(spacing: 3) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 10))
                    Text("\(entry.streak)")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                }
                .foregroundStyle(.white.opacity(0.5))
            }

            VStack(spacing: 8) {
                ForEach(entry.exercises) { exercise in
                    HStack {
                        Text(exercise.name)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(.white.opacity(exercise.isComplete ? 0.4 : 0.9))

                        Spacer()

                        Text("\(exercise.completedSets)/\(exercise.totalSets)")
                            .font(.system(size: 12, weight: .medium, design: .monospaced))
                            .foregroundStyle(.white.opacity(0.4))

                        HStack(spacing: 4) {
                            ForEach(0..<exercise.totalSets, id: \.self) { i in
                                Circle()
                                    .fill(i < exercise.completedSets ? Color.green : Color.white.opacity(0.08))
                                    .frame(width: 10, height: 10)
                            }
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(surfaceColor)
                    .clipShape(.rect(cornerRadius: 10, style: .continuous))
                }
            }

            Spacer(minLength: 0)

            Text(entry.lastUpdate, format: .dateTime.hour().minute())
                .font(.system(size: 10, weight: .regular))
                .foregroundStyle(.white.opacity(0.25))
        }
        .padding(.vertical, 4)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .containerBackground(bgColor, for: .widget)
    }
}
