import SwiftUI
import SwiftData
import WidgetKit

struct TrackerView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @Query(sort: \Program.sortOrder) private var programs: [Program]
    @Query(sort: \DayLog.date, order: .reverse) private var allDayLogs: [DayLog]
    @State private var selectedDate: Date = Calendar.current.startOfDay(for: Date())
    @State private var selectedProgramID: UUID?
    @State private var noteTarget: NoteTarget?
    @State private var dataService: RehabDataService?
    @State private var isLoaded = false
    @State private var previousProgress: Double = 0

    private var selectedProgram: Program? {
        if let id = selectedProgramID {
            return programs.first { $0.id == id }
        }
        return programs.first
    }

    private var isToday: Bool {
        Calendar.current.isDateInToday(selectedDate)
    }

    private var currentDayLog: DayLog? {
        guard let program = selectedProgram else { return nil }
        let target = Calendar.current.startOfDay(for: selectedDate)
        let programID = program.id
        return allDayLogs.first {
            Calendar.current.isDate($0.date, inSameDayAs: target) && $0.program?.id == programID
        }
    }

    private var sortedExerciseLogs: [ExerciseLog] {
        (currentDayLog?.exerciseLogs ?? [])
            .sorted { ($0.exercise?.sortOrder ?? 0) < ($1.exercise?.sortOrder ?? 0) }
    }

    private var streak: Int {
        guard let program = selectedProgram else { return 0 }
        return dataService?.currentStreak(for: program) ?? 0
    }

    private var progress: Double {
        currentDayLog?.completionFraction ?? 0
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                header

                if programs.count > 1 {
                    programPicker
                }

                WeekStripView(selectedDate: selectedDate) { date in
                    selectedDate = date
                }

                ProgressHeaderView(
                    progress: progress,
                    streak: streak,
                    isToday: isToday
                )

                if sortedExerciseLogs.isEmpty && isToday {
                    ContentUnavailableView(
                        String(localized: "tracker.empty.title"),
                        systemImage: "figure.run",
                        description: Text(String(localized: "tracker.empty.description"))
                    )
                    .foregroundStyle(.white.opacity(0.5))
                } else {
                    exerciseSection
                }
            }
            .padding(.bottom, 100)
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background.ignoresSafeArea())
        .sheet(item: $noteTarget) { target in
            SetNoteSheet(
                exerciseName: target.exerciseName,
                setIndex: target.setIndex,
                existingText: target.existingText,
                onSave: { text in saveNote(text, for: target) },
                onDelete: { deleteNote(for: target) }
            )
        }
        .task {
            let service = RehabDataService(modelContext: modelContext)
            dataService = service
            service.seedDefaultExercises()
            if let program = selectedProgram {
                service.syncTodayLog(for: program)
            }
            previousProgress = progress
            withAnimation(.easeOut(duration: 0.3).delay(0.1)) {
                isLoaded = true
            }
        }
        .onChange(of: selectedProgramID) {
            guard let program = selectedProgram else { return }
            dataService?.syncTodayLog(for: program)
            isLoaded = false
            withAnimation(.easeOut(duration: 0.3).delay(0.1)) {
                isLoaded = true
            }
        }
        .onChange(of: programs.count) {
            if selectedProgramID == nil, let first = programs.first {
                selectedProgramID = first.id
            }
        }
        .onChange(of: progress) {
            if progress >= 1.0 && previousProgress < 1.0 {
                HapticManager.dayCompleted()
            }
            previousProgress = progress
        }
        .onChange(of: scenePhase) {
            if scenePhase == .active {
                selectedDate = Calendar.current.startOfDay(for: Date())
                if let program = selectedProgram {
                    dataService?.syncTodayLog(for: program)
                }
                scheduleReminders()
            }
        }
    }

    private var header: some View {
        HStack {
            Text(isToday
                ? String(localized: "tracker.title.today")
                : selectedDate.formatted(.dateTime.weekday(.wide).day().month())
            )
            .font(.system(size: 38, weight: .bold, design: .rounded))
            .foregroundStyle(.white)

            Spacer()

            if streak > 0 {
                HStack(spacing: 3) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 11))
                    Text("\(streak)")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                }
                .foregroundStyle(.white.opacity(0.5))
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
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

    private var exerciseSection: some View {
        LazyVStack(spacing: 12) {
            ForEach(Array(sortedExerciseLogs.enumerated()), id: \.element.id) { index, log in
                ExerciseRowView(
                    exerciseLog: log,
                    isReadOnly: !isToday,
                    onToggleSet: { setIndex in toggleSet(setIndex, for: log) },
                    onNoteTap: { setIndex in openNote(setIndex, for: log) },
                    onDayCompleted: { HapticManager.dayCompleted() }
                )
                .opacity(isLoaded ? 1 : 0)
                .offset(y: isLoaded ? 0 : 20)
                .animation(
                    .spring(response: 0.5, dampingFraction: 0.8).delay(Double(index) * 0.05),
                    value: isLoaded
                )
            }

            if !isToday {
                pastDayNotes
            }
        }
        .padding(.horizontal, 16)
    }

    private var pastDayNotes: some View {
        let logsWithNotes = sortedExerciseLogs.filter { !(($0.notes ?? []).isEmpty) }
        return Group {
            if !logsWithNotes.isEmpty {
                VStack(alignment: .leading, spacing: 16) {
                    ForEach(logsWithNotes) { log in
                        let notes = (log.notes ?? []).sorted { $0.setIndex < $1.setIndex }
                        VStack(alignment: .leading, spacing: 6) {
                            Text(log.exercise?.name ?? "")
                                .font(.caption.weight(.medium))
                                .foregroundStyle(.white.opacity(0.3))

                            ForEach(notes) { note in
                                Text(note.text)
                                    .font(.callout)
                                    .foregroundStyle(.white.opacity(0.5))
                            }
                        }
                    }
                }
                .padding(16)
                .background(Color.white.opacity(0.05))
                .clipShape(.rect(cornerRadius: 16, style: .continuous))
            }
        }
    }

    private func toggleSet(_ setIndex: Int, for log: ExerciseLog) {
        let setsPerDay = log.exercise?.setsPerDay ?? 0
        if setIndex < log.completedSets {
            log.completedSets = setIndex
        } else {
            log.completedSets = min(setIndex + 1, setsPerDay)
        }
        try? modelContext.save()
        WidgetCenter.shared.reloadAllTimelines()
        scheduleReminders()
    }

    private func openNote(_ setIndex: Int, for log: ExerciseLog) {
        let existingNote = log.note(for: setIndex)
        noteTarget = NoteTarget(
            exerciseLogId: log.id,
            exerciseName: log.exercise?.name ?? "",
            setIndex: setIndex,
            existingText: existingNote?.text ?? ""
        )
    }

    private func saveNote(_ text: String, for target: NoteTarget) {
        guard let log = sortedExerciseLogs.first(where: { $0.id == target.exerciseLogId }) else { return }
        if let existing = log.note(for: target.setIndex) {
            existing.text = String(text.prefix(200))
            existing.timestamp = Date()
        } else {
            let note = SetNote(setIndex: target.setIndex, text: text)
            note.exerciseLog = log
            modelContext.insert(note)
        }
        try? modelContext.save()
    }

    private func deleteNote(for target: NoteTarget) {
        guard let log = sortedExerciseLogs.first(where: { $0.id == target.exerciseLogId }),
              let note = log.note(for: target.setIndex) else { return }
        modelContext.delete(note)
        try? modelContext.save()
    }

    private func scheduleReminders() {
        guard let program = selectedProgram else { return }
        guard UserDefaults.standard.bool(forKey: "remindersEnabled") else { return }
        let remaining = dataService?.remainingSetsToday(for: program) ?? 0
        guard let timesData = UserDefaults.standard.data(forKey: "reminderTimesData"),
              let times = try? JSONDecoder().decode([ReminderTime].self, from: timesData) else { return }

        let components = times.map { time -> DateComponents in
            var dc = DateComponents()
            dc.hour = time.hour
            dc.minute = time.minute
            return dc
        }

        Task {
            await NotificationService.scheduleReminders(times: components, remainingSets: remaining)
        }
    }
}

struct NoteTarget: Identifiable {
    let id = UUID()
    let exerciseLogId: UUID
    let exerciseName: String
    let setIndex: Int
    let existingText: String
}
