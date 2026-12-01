import SwiftUI

struct ContentView: View {
    @Environment(LocalStore.self) private var store

    var body: some View {
        @Bindable var bindableStore = store

        TabView {
            TodayView()
                .tabItem {
                    Label("Today", systemImage: "flame.fill")
                }

            ProgressionsView()
                .tabItem {
                    Label("Progressions", systemImage: "list.number")
                }

            StatsView()
                .tabItem {
                    Label("Stats", systemImage: "chart.bar.fill")
                }
        }
        .tint(VulpesTheme.emerald)
        .preferredColorScheme(.dark)
        .fullScreenCover(isPresented: $bindableStore.isWorkoutPresented) {
            ActiveWorkoutView()
        }
    }
}
