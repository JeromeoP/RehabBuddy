import SwiftUI
import WidgetKit

struct MediumWidgetView: View {
    let entry: RehabWidgetEntry

    private let bgColor = Color(red: 0.067, green: 0.067, blue: 0.067)

    var body: some View {
        HStack(spacing: 16) {
            VStack(spacing: 6) {
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.08), lineWidth: 8)

                    Circle()
                        .trim(from: 0, to: entry.progress)
                        .stroke(Color.green, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .shadow(color: .green.opacity(0.35), radius: 8)
                        .rotationEffect(.degrees(-90))

                    Text("\(Int(entry.progress * 100))%")
                        .font(.system(size: 24, weight: .heavy, design: .rounded))
                        .foregroundStyle(.white)
                }
                .frame(width: 76, height: 76)

                if entry.streak > 0 {
                    HStack(spacing: 2) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 8))
                        Text("\(entry.streak)")
                            .font(.system(size: 10, weight: .semibold, design: .rounded))
                    }
                    .foregroundStyle(.white.opacity(0.5))
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                ForEach(entry.exercises.prefix(4)) { exercise in
                    HStack(spacing: 8) {
                        exerciseBar(fraction: exercise.fraction, isComplete: exercise.isComplete)

                        Text(exercise.name)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.white.opacity(exercise.isComplete ? 0.4 : 0.8))
                            .lineLimit(1)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(4)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .containerBackground(bgColor, for: .widget)
    }

    private func exerciseBar(fraction: Double, isComplete: Bool) -> some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.white.opacity(0.08))
                    .frame(width: geometry.size.width, height: 4)

                RoundedRectangle(cornerRadius: 2)
                    .fill(isComplete ? Color.green : Color.white.opacity(0.4))
                    .frame(width: geometry.size.width * fraction, height: 4)
            }
        }
        .frame(width: 40, height: 4)
    }
}
