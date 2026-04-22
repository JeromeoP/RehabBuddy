import SwiftUI
import SwiftData

enum AppTab {
    case tracker
    case stats
    case settings
}

struct ContentView: View {
    @State private var selectedTab: AppTab = .tracker

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch selectedTab {
                case .tracker:
                    TrackerView()
                case .stats:
                    StatsView()
                case .settings:
                    SettingsView()
                }
            }

            floatingTabBar
        }
        .ignoresSafeArea(.keyboard)
    }

    private var floatingTabBar: some View {
        HStack(spacing: 36) {
            tabButton(icon: "checkmark.circle.fill", tab: .tracker)
            tabButton(icon: "chart.bar.fill", tab: .stats)
            tabButton(icon: "gearshape", tab: .settings)
        }
        .padding(.horizontal, 32)
        .padding(.vertical, 14)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay(
            Capsule()
                .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
        )
        .padding(.bottom, 8)
    }

    private func tabButton(icon: String, tab: AppTab) -> some View {
        Button(icon, systemImage: icon) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                selectedTab = tab
            }
        }
        .labelStyle(.iconOnly)
        .font(.system(size: 22, weight: .medium))
        .foregroundStyle(selectedTab == tab ? .white : .white.opacity(0.4))
        .symbolEffect(.bounce, value: selectedTab == tab)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [
            Program.self,
            ExerciseDefinition.self,
            DayLog.self,
            ExerciseLog.self,
            SetNote.self,
        ], inMemory: true)
        .preferredColorScheme(.dark)
}
