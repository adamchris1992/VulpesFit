import Charts
import SwiftUI

struct StatsView: View {
    @Environment(LocalStore.self) private var store

    var body: some View {
        let currentWeek = store.state.currentWeekNumber
        let thisWeek = StatsCalculator.summary(forWeek: currentWeek, state: store.state, ladders: store.ladders)
        let baselineWeek = StatsCalculator.summary(forWeek: 1, state: store.state, ladders: store.ladders)
        let prevWeek = currentWeek > 1
            ? StatsCalculator.summary(forWeek: currentWeek - 1, state: store.state, ladders: store.ladders)
            : baselineWeek

        let repDelta = thisWeek.totalReps - prevWeek.totalReps
        let holdDelta = thisWeek.totalHoldSeconds - prevWeek.totalHoldSeconds
        let tierScore = StatsCalculator.effectiveStrengthScore(state: store.state, ladders: store.ladders)
        let streak = StatsCalculator.currentStreakDays(workouts: store.state.completedWorkouts)
        let muscleBalance = StatsCalculator.weeklyMuscleBalance(week: currentWeek, state: store.state, ladders: store.ladders)

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    // Top KPI Row
                    HStack(spacing: 10) {
                        kpiCard(title: "Tier Score", value: "\(tierScore)", color: VulpesTheme.emerald)
                        kpiCard(title: "Streak", value: "\(streak)d", color: VulpesTheme.amber)
                        kpiCard(title: "Total XP", value: "\(store.state.totalXP)", color: VulpesTheme.textPrimary)
                    }

                    // Week-over-Week Comparison
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Week \(currentWeek) vs. \(currentWeek > 1 ? "Week \(currentWeek - 1)" : "Week 1 Baseline")")
                            .font(.headline)
                            .foregroundStyle(VulpesTheme.textPrimary)

                        HStack(spacing: 10) {
                            deltaCard(
                                title: "Total Reps",
                                value: "\(thisWeek.totalReps)",
                                delta: currentWeek > 1 ? repDelta : nil,
                                unit: ""
                            )
                            deltaCard(
                                title: "Hold Time",
                                value: "\(thisWeek.totalHoldSeconds)s",
                                delta: currentWeek > 1 ? holdDelta : nil,
                                unit: "s"
                            )
                        }

                        HStack(spacing: 10) {
                            deltaCard(
                                title: "Workouts",
                                value: "\(thisWeek.workoutsCompleted)/3",
                                delta: nil,
                                unit: ""
                            )
                            deltaCard(
                                title: "Skill Checks Passed",
                                value: "\(thisWeek.skillChecksPassed)",
                                delta: nil,
                                unit: ""
                            )
                        }
                    }

                    // Weekly Muscle Distribution Chart
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Weekly Muscle Balance (Sets)")
                            .font(.headline)
                            .foregroundStyle(VulpesTheme.textPrimary)

                        if muscleBalance.allSatisfy({ $0.setsLogged == 0 }) {
                            Text("Complete a workout this week to populate your muscle distribution.")
                                .font(.subheadline)
                                .foregroundStyle(VulpesTheme.textSecondary)
                                .padding(.vertical, 20)
                        } else {
                            Chart(muscleBalance) { entry in
                                BarMark(
                                    x: .value("Sets", entry.setsLogged),
                                    y: .value("Group", entry.muscleGroup.shortName)
                                )
                                .foregroundStyle(VulpesTheme.emerald)
                                .cornerRadius(4)
                            }
                            .chartXAxis {
                                AxisMarks(values: .automatic(desiredCount: 4)) { _ in
                                    AxisGridLine().foregroundStyle(VulpesTheme.border)
                                    AxisValueLabel().foregroundStyle(VulpesTheme.textSecondary)
                                }
                            }
                            .chartYAxis {
                                AxisMarks { _ in
                                    AxisValueLabel().foregroundStyle(VulpesTheme.textPrimary)
                                }
                            }
                            .frame(height: 220)
                        }
                    }
                    .padding(16)
                    .vulpesCard()

                    // Active Ladder PRs
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Ladder PRs & Tiers")
                            .font(.headline)
                            .foregroundStyle(VulpesTheme.textPrimary)

                        let activePRs = store.ladders.filter { store.progress(for: $0.id).bestPerformance > 0 }
                        if activePRs.isEmpty {
                            Text("Log your first sets to record personal bests.")
                                .font(.subheadline)
                                .foregroundStyle(VulpesTheme.textSecondary)
                                .padding(14)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .vulpesCard()
                        } else {
                            ForEach(activePRs) { ladder in
                                let prog = store.progress(for: ladder.id)
                                let step = ladder.step(forTier: prog.currentTier)
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(ladder.name)
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundStyle(VulpesTheme.textPrimary)
                                        Text("Tier \(prog.currentTier): \(step.name)")
                                            .font(.caption)
                                            .foregroundStyle(VulpesTheme.textSecondary)
                                    }
                                    Spacer()
                                    Text("PR \(prog.bestPerformance) \(step.trackingType.unitLabel)")
                                        .font(.subheadline.weight(.bold).monospacedDigit())
                                        .foregroundStyle(VulpesTheme.emerald)
                                }
                                .padding(12)
                                .vulpesCard()
                            }
                        }
                    }

                    // Recent Workouts
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Workout History")
                            .font(.headline)
                            .foregroundStyle(VulpesTheme.textPrimary)

                        if store.state.completedWorkouts.isEmpty {
                            Text("No completed workouts yet.")
                                .font(.subheadline)
                                .foregroundStyle(VulpesTheme.textSecondary)
                                .padding(14)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .vulpesCard()
                        } else {
                            ForEach(store.state.completedWorkouts.reversed().prefix(12)) { workout in
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        HStack(spacing: 6) {
                                            Text(workout.workoutDay.title)
                                                .font(.subheadline.weight(.bold))
                                                .foregroundStyle(VulpesTheme.textPrimary)
                                            Text("Week \(workout.weekNumber)")
                                                .font(.caption.monospacedDigit())
                                                .foregroundStyle(VulpesTheme.emerald)
                                            if workout.isWeek1Placement {
                                                Text("PLACEMENT")
                                                    .font(.caption2.weight(.bold))
                                                    .foregroundStyle(VulpesTheme.amber)
                                            }
                                        }
                                        Text(workout.completedAt.formatted(date: .abbreviated, time: .shortened))
                                            .font(.caption)
                                            .foregroundStyle(VulpesTheme.textSecondary)
                                    }
                                    Spacer()
                                    VStack(alignment: .trailing, spacing: 2) {
                                        Text("\(workout.sets.count) sets")
                                            .font(.subheadline.weight(.bold).monospacedDigit())
                                            .foregroundStyle(VulpesTheme.emerald)
                                        Text("\(max(1, workout.durationSeconds / 60)) min")
                                            .font(.caption2.monospacedDigit())
                                            .foregroundStyle(VulpesTheme.textSecondary)
                                    }
                                }
                                .padding(12)
                                .vulpesCard()
                            }
                        }
                    }
                }
                .padding(16)
            }
            .background(VulpesTheme.background)
            .navigationTitle("Stats")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func kpiCard(title: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(VulpesTheme.textSecondary)
            Text(value)
                .font(.title3.weight(.bold).monospacedDigit())
                .foregroundStyle(color)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .vulpesCard()
    }

    private func deltaCard(title: String, value: String, delta: Int?, unit: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(VulpesTheme.textSecondary)
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(value)
                    .font(.title3.weight(.bold).monospacedDigit())
                    .foregroundStyle(VulpesTheme.textPrimary)
                if let delta {
                    let sign = delta >= 0 ? "+" : ""
                    Text("\(sign)\(delta)\(unit)")
                        .font(.caption.weight(.bold).monospacedDigit())
                        .foregroundStyle(delta >= 0 ? VulpesTheme.emerald : VulpesTheme.amber)
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .vulpesCard()
    }
}
