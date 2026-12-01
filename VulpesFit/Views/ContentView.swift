import SwiftUI

struct ContentView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        @Bindable var bindableStore = store

        Group {
            if store.hasCompletedOnboarding {
                TabView {
                    TodayView()
                        .tabItem {
                            Label("Today", systemImage: "flame.fill")
                        }

                    SkillMapView()
                        .tabItem {
                            Label("Skill Map", systemImage: "point.3.connected.trianglepath.dotted")
                        }

                    GoalsAndGearView()
                        .tabItem {
                            Label("Goals & Gear", systemImage: "flag.fill")
                        }

                    HistoryAndDataView()
                        .tabItem {
                            Label("History", systemImage: "chart.bar.fill")
                        }
                }
                .tint(VulpesTheme.emerald)
            } else {
                OnboardingView()
            }
        }
        .preferredColorScheme(.dark)
        .fullScreenCover(isPresented: $bindableStore.isWorkoutPresented) {
            ActiveWorkoutView()
        }
    }
}
