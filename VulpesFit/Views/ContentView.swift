import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            WorkoutView()
                .tabItem {
                    Label("Workout", systemImage: "figure.strengthtraining.traditional")
                }

            ProgressionsView()
                .tabItem {
                    Label("Progressions", systemImage: "list.number")
                }

            HistoryView()
                .tabItem {
                    Label("History", systemImage: "clock.arrow.circlepath")
                }
        }
        .tint(VulpesTheme.accent)
        .preferredColorScheme(.dark)
    }
}
