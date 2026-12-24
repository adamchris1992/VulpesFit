import SwiftUI

struct HistoryView: View {
    @Environment(LocalStore.self) private var store

    var body: some View {
        NavigationStack {
            Group {
                if store.state.history.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "clock")
                            .font(.system(size: 36))
                            .foregroundStyle(VulpesTheme.textMuted)
                        Text("No workouts yet")
                            .font(.headline)
                            .foregroundStyle(VulpesTheme.textPrimary)
                        Text("Finish a workout on the Workout tab and it will show up here.")
                            .font(.subheadline)
                            .foregroundStyle(VulpesTheme.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(32)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(VulpesTheme.background)
                } else {
                    List {
                        ForEach(store.state.history) { entry in
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Text("Week \(entry.weekNumber) • \(entry.day.title)")
                                        .font(.headline)
                                        .foregroundStyle(VulpesTheme.accent)
                                    Spacer()
                                    Text(entry.completedAt.formatted(date: .abbreviated, time: .shortened))
                                        .font(.caption)
                                        .foregroundStyle(VulpesTheme.textMuted)
                                }

                                VStack(alignment: .leading, spacing: 4) {
                                    ForEach(entry.exercises) { ex in
                                        HStack(spacing: 6) {
                                            Text("•")
                                                .foregroundStyle(VulpesTheme.textMuted)
                                            Text(ex.exerciseName)
                                                .font(.subheadline)
                                                .foregroundStyle(VulpesTheme.textPrimary)
                                        }
                                    }
                                }
                            }
                            .padding(14)
                            .vulpesCard()
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                        }
                        .onDelete { offsets in
                            for index in offsets {
                                let id = store.state.history[index].id
                                store.deleteHistoryEntry(id: id)
                            }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .background(VulpesTheme.background)
                }
            }
            .navigationTitle("History")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(VulpesTheme.background, for: .navigationBar)
        }
    }
}
