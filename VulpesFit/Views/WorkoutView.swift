import SwiftUI

struct WorkoutView: View {
    @Environment(LocalStore.self) private var store

    var body: some View {
        let day = store.state.nextDay
        let todaysLadders = MasterCatalog.ladders(for: day)

        NavigationStack {
            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        // Header
                        VStack(alignment: .leading, spacing: 4) {
                            Text("WEEK \(store.state.weekNumber) • \(day.title.uppercased())")
                                .font(.caption.weight(.bold).monospacedDigit())
                                .foregroundStyle(VulpesTheme.accent)

                            Text("VulpesFit")
                                .font(.largeTitle.bold())
                                .foregroundStyle(VulpesTheme.textPrimary)

                            Text(day.subtitle)
                                .font(.subheadline)
                                .foregroundStyle(VulpesTheme.textSecondary)
                        }
                        .padding(.bottom, 6)

                        // Exercise List
                        VStack(spacing: 10) {
                            ForEach(Array(todaysLadders.enumerated()), id: \.element.id) { index, ladder in
                                let tierIdx = store.tierIndex(for: ladder.id)
                                let exerciseName = ladder.exerciseName(at: tierIdx)
                                let isChecked = store.checkedLadderIds.contains(ladder.id)

                                Button {
                                    store.toggleChecked(ladderId: ladder.id)
                                } label: {
                                    HStack(spacing: 14) {
                                        Image(systemName: isChecked ? "checkmark.circle.fill" : "circle")
                                            .font(.title3)
                                            .foregroundStyle(isChecked ? VulpesTheme.accent : VulpesTheme.textMuted)

                                        VStack(alignment: .leading, spacing: 3) {
                                            Text("\(index + 1). \(ladder.name.uppercased())")
                                                .font(.caption2.weight(.bold))
                                                .foregroundStyle(VulpesTheme.textSecondary)

                                            Text(exerciseName)
                                                .font(.headline)
                                                .foregroundStyle(isChecked ? VulpesTheme.textSecondary : VulpesTheme.textPrimary)
                                                .strikethrough(isChecked, color: VulpesTheme.textMuted)
                                                .multilineTextAlignment(.leading)

                                            Text("Tier \(tierIdx + 1) of \(ladder.tiers.count)")
                                                .font(.caption.monospacedDigit())
                                                .foregroundStyle(VulpesTheme.textMuted)
                                        }

                                        Spacer()
                                    }
                                    .padding(16)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .vulpesCard(border: isChecked ? VulpesTheme.accent.opacity(0.45) : VulpesTheme.border)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(16)
                    .padding(.bottom, 12)
                }

                // Bottom Done Button
                VStack(spacing: 0) {
                    Divider()
                        .overlay(VulpesTheme.border)

                    Button {
                        store.completeCurrentWorkout()
                    } label: {
                        Text("Done")
                            .font(.headline.weight(.bold))
                            .foregroundStyle(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(VulpesTheme.accent)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }
                .background(VulpesTheme.background)
            }
            .background(VulpesTheme.background)
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}
