import SwiftUI

struct TodayView: View {
    @Environment(LocalStore.self) private var store

    var body: some View {
        let currentDay = store.state.nextWorkoutDay
        let todaysLadders = MasterCatalog.ladders(for: currentDay)
        let pendingSkillChecks = store.ladders.filter { store.progress(for: $0.id).pendingSkillCheckTier != nil }
        let weekBalance = StatsCalculator.weeklyMuscleBalance(
            week: store.state.currentWeekNumber,
            state: store.state,
            ladders: store.ladders
        )

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    // Header + Week / Day / XP
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 8) {
                                Text("WEEK \(store.state.currentWeekNumber) • \(currentDay.title.uppercased())")
                                    .font(.caption.weight(.bold).monospacedDigit())
                                    .foregroundStyle(VulpesTheme.emerald)
                                if store.state.isWeek1PlacementActive {
                                    Text("PLACEMENT")
                                        .font(.caption2.weight(.bold))
                                        .foregroundStyle(.black)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 3)
                                        .background(VulpesTheme.amber)
                                        .clipShape(Capsule())
                                }
                            }
                            Text("VulpesFit")
                                .font(.title.bold())
                                .foregroundStyle(VulpesTheme.textPrimary)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("\(store.state.totalXP) XP")
                                .font(.headline.weight(.bold).monospacedDigit())
                                .foregroundStyle(VulpesTheme.emerald)
                            Text("Tier Score \(StatsCalculator.effectiveStrengthScore(state: store.state, ladders: store.ladders))")
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(VulpesTheme.textSecondary)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .vulpesCard()
                    }

                    // Prominent Start Workout CTA
                    Button {
                        store.startWorkout()
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Start Week \(store.state.currentWeekNumber) • \(currentDay.title)")
                                    .font(.title3.bold())
                                Text("\(currentDay.subtitle) • \(todaysLadders.count) movements")
                                    .font(.caption.weight(.medium))
                            }
                            Spacer()
                            Image(systemName: "play.fill")
                                .font(.title2)
                        }
                        .foregroundStyle(.black)
                        .padding(18)
                        .frame(maxWidth: .infinity)
                        .background(VulpesTheme.emerald)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }

                    // Active Skill Checks Ready
                    if !pendingSkillChecks.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Label("Skill Checks Ready", systemImage: "star.circle.fill")
                                .font(.headline)
                                .foregroundStyle(VulpesTheme.amber)

                            ForEach(pendingSkillChecks) { ladder in
                                let prog = store.progress(for: ladder.id)
                                if let nextTier = prog.pendingSkillCheckTier {
                                    let nextStep = ladder.step(forTier: nextTier)
                                    HStack {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(ladder.name)
                                                .font(.caption.weight(.bold))
                                                .foregroundStyle(VulpesTheme.amber)
                                            Text("Test Tier \(nextTier): \(nextStep.name)")
                                                .font(.subheadline.weight(.semibold))
                                                .foregroundStyle(VulpesTheme.textPrimary)
                                        }
                                        Spacer()
                                        Text(nextStep.targetLabel)
                                            .font(.caption.weight(.bold).monospacedDigit())
                                            .foregroundStyle(VulpesTheme.amber)
                                    }
                                    .padding(14)
                                    .vulpesCard(border: VulpesTheme.amber.opacity(0.6))
                                }
                            }
                        }
                    }

                    // Today's Movement Ladders
                    VStack(alignment: .leading, spacing: 10) {
                        Text("\(currentDay.title) Movements")
                            .font(.headline)
                            .foregroundStyle(VulpesTheme.textPrimary)

                        ForEach(todaysLadders) { ladder in
                            let prog = store.progress(for: ladder.id)
                            let step = ladder.step(forTier: prog.currentTier)
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(ladder.muscleGroup.shortName.uppercased())
                                        .font(.caption2.weight(.bold))
                                        .foregroundStyle(VulpesTheme.emerald)
                                    Text(step.name)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(VulpesTheme.textPrimary)
                                    Text("Tier \(prog.currentTier)/\(ladder.steps.count) • \(step.equipmentNote)")
                                        .font(.caption)
                                        .foregroundStyle(VulpesTheme.textSecondary)
                                }
                                Spacer()
                                VStack(alignment: .trailing, spacing: 2) {
                                    Text(step.targetLabel)
                                        .font(.subheadline.weight(.bold).monospacedDigit())
                                        .foregroundStyle(VulpesTheme.textPrimary)
                                    if prog.pendingSkillCheckTier != nil {
                                        Text("SKILL CHECK")
                                            .font(.caption2.weight(.bold))
                                            .foregroundStyle(VulpesTheme.amber)
                                    }
                                }
                            }
                            .padding(14)
                            .vulpesCard()
                        }
                    }

                    // Weekly Muscle Balance Summary
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Week \(store.state.currentWeekNumber) Muscle Balance")
                            .font(.headline)
                            .foregroundStyle(VulpesTheme.textPrimary)

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                            ForEach(weekBalance.filter { $0.muscleGroup != .compoundUpper && $0.muscleGroup != .isometricHolds }) { entry in
                                HStack {
                                    Text(entry.muscleGroup.shortName)
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(VulpesTheme.textSecondary)
                                    Spacer()
                                    Text("\(entry.setsLogged) sets")
                                        .font(.caption.weight(.bold).monospacedDigit())
                                        .foregroundStyle(entry.setsLogged > 0 ? VulpesTheme.emerald : VulpesTheme.textMuted)
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                                .vulpesCard()
                            }
                        }
                    }
                }
                .padding(16)
            }
            .background(VulpesTheme.background)
        }
    }
}
