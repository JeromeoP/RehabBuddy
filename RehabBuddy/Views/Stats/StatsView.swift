import SwiftUI
import SwiftData

struct StatsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Program.sortOrder) private var programs: [Program]
    @State private var selectedProgramID: UUID?
    @State private var dataService: RehabDataService?

    private var selectedProgram: Program? {
        if let id = selectedProgramID {
            return programs.first { $0.id == id }
        }
        return programs.first
    }

    private var currentStreak: Int {
        guard let program = selectedProgram else { return 0 }
        return dataService?.currentStreak(for: program) ?? 0
    }

    private var longestStreak: Int {
        guard let program = selectedProgram else { return 0 }
        return dataService?.longestStreak(for: program) ?? 0
    }

    private var thisWeek: RehabDataService.WeeklyVolume {
        guard let program = selectedProgram else { return .init() }
        return dataService?.weeklyVolume(for: program, weeksAgo: 0) ?? .init()
    }

    private var lastWeek: RehabDataService.WeeklyVolume {
        guard let program = selectedProgram else { return .init() }
        return dataService?.weeklyVolume(for: program, weeksAgo: 1) ?? .init()
    }

    private var completionData: [Date: Double] {
        guard let program = selectedProgram else { return [:] }
        return dataService?.completionMap(for: program, days: 84) ?? [:]
    }

    private var hasTimeExercises: Bool {
        guard let program = selectedProgram else { return false }
        return (program.exercises ?? []).contains { $0.trackingType == "time" }
    }

    private var hasRepExercises: Bool {
        guard let program = selectedProgram else { return false }
        return (program.exercises ?? []).contains { $0.trackingType == "reps" }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                Text(String(localized: "stats.title"))
                    .font(.system(size: 38, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.top, 16)

                if programs.count > 1 {
                    programPicker
                }

                streakSection

                HeatmapView(completionData: completionData)
                    .padding(.horizontal, 16)

                volumeSection
            }
            .padding(.bottom, 100)
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background.ignoresSafeArea())
        .task {
            dataService = RehabDataService(modelContext: modelContext)
        }
    }

    private var programPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(programs) { program in
                    let isSelected = program.id == (selectedProgramID ?? programs.first?.id)
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            selectedProgramID = program.id
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: program.icon)
                                .font(.system(size: 13))
                            Text(program.name)
                                .font(.system(size: 14, weight: .medium))
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(isSelected ? Color.white.opacity(0.12) : Color.white.opacity(0.05))
                        .clipShape(Capsule())
                        .foregroundStyle(isSelected ? .white : .white.opacity(0.5))
                    }
                }
            }
            .padding(.horizontal, 20)
        }
    }

    private var streakSection: some View {
        HStack(spacing: 16) {
            statCard(
                value: "\(currentStreak)",
                label: String(localized: "stats.currentStreak"),
                icon: "flame.fill"
            )

            statCard(
                value: "\(longestStreak)",
                label: String(localized: "stats.longestStreak"),
                icon: "trophy.fill"
            )
        }
        .padding(.horizontal, 16)
    }

    private var volumeSection: some View {
        VStack(spacing: 12) {
            Text(String(localized: "stats.volume"))
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white.opacity(0.5))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)

            volumeRow(
                label: String(localized: "stats.totalSets"),
                thisWeekValue: thisWeek.totalSets,
                lastWeekValue: lastWeek.totalSets,
                unit: ""
            )

            if hasTimeExercises {
                volumeRow(
                    label: String(localized: "stats.totalTime"),
                    thisWeekValue: thisWeek.totalTime,
                    lastWeekValue: lastWeek.totalTime,
                    unit: "s"
                )
            }

            if hasRepExercises {
                volumeRow(
                    label: String(localized: "stats.totalReps"),
                    thisWeekValue: thisWeek.totalReps,
                    lastWeekValue: lastWeek.totalReps,
                    unit: ""
                )
            }
        }
    }

    private func statCard(value: String, label: String, icon: String) -> some View {
        VStack(spacing: 8) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.accent)
                Text(value)
                    .font(.system(size: 36, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .contentTransition(.numericText())
            }
            Text(label)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.white.opacity(0.4))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(Color.white.opacity(0.05))
        .clipShape(.rect(cornerRadius: 16, style: .continuous))
    }

    private func volumeRow(label: String, thisWeekValue: Int, lastWeekValue: Int, unit: String) -> some View {
        let delta = thisWeekValue - lastWeekValue
        let deltaIcon = delta > 0 ? "arrow.up.right" : delta < 0 ? "arrow.down.right" : "equal"
        let deltaColor: Color = delta > 0 ? Theme.accent : delta < 0 ? .red.opacity(0.7) : .white.opacity(0.3)

        return HStack {
            Text(label)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(.white.opacity(0.7))

            Spacer()

            Text("\(thisWeekValue)\(unit)")
                .font(.system(size: 15, weight: .semibold, design: .monospaced))
                .foregroundStyle(.white)

            Image(systemName: deltaIcon)
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(deltaColor)
                .frame(width: 16)

            Text("\(lastWeekValue)\(unit)")
                .font(.system(size: 13, weight: .medium, design: .monospaced))
                .foregroundStyle(.white.opacity(0.3))
                .frame(width: 50, alignment: .trailing)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(Color.white.opacity(0.05))
        .clipShape(.rect(cornerRadius: 12, style: .continuous))
        .padding(.horizontal, 16)
    }
}
