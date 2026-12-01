import SwiftUI

struct ProgressionsView: View {
    @Environment(LocalStore.self) private var store

    @State private var selectedGroup: MuscleGroup? = nil
    @State private var inspectedLadder: ExerciseLadder?

    var body: some View {
        let filtered = store.ladders.filter { selectedGroup == nil || $0.muscleGroup == selectedGroup }

        NavigationStack {
            VStack(spacing: 0) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        filterChip(title: "All", isSelected: selectedGroup == nil) {
                            selectedGroup = nil
                        }
                        ForEach(MuscleGroup.allCases) { group in
                            filterChip(title: group.shortName, isSelected: selectedGroup == group) {
                                selectedGroup = group
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                }
                .background(VulpesTheme.surface)

                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(filtered) { ladder in
                            let prog = store.progress(for: ladder.id)
                            let currentStep = ladder.step(forTier: prog.currentTier)

                            Button {
                                inspectedLadder = ladder
                            } label: {
                                VStack(alignment: .leading, spacing: 10) {
                                    HStack {
                                        Text(ladder.muscleGroup.shortName.uppercased())
                                            .font(.caption2.weight(.bold))
                                            .foregroundStyle(VulpesTheme.emerald)
                                        Spacer()
                                        Text(ladder.workoutDay.title)
                                            .font(.caption2.weight(.bold))
                                            .foregroundStyle(VulpesTheme.textSecondary)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 3)
                                            .background(VulpesTheme.surfaceElevated)
                                            .clipShape(Capsule())
                                    }

                                    Text(ladder.name)
                                        .font(.headline)
                                        .foregroundStyle(VulpesTheme.textPrimary)

                                    HStack {
                                        Text("Active: Tier \(prog.currentTier) — \(currentStep.name)")
                                            .font(.subheadline.weight(.medium))
                                            .foregroundStyle(VulpesTheme.textSecondary)
                                        Spacer()
                                        Text("\(prog.currentTier)/\(ladder.steps.count)")
                                            .font(.subheadline.weight(.bold).monospacedDigit())
                                            .foregroundStyle(VulpesTheme.emerald)
                                    }

                                    ProgressView(
                                        value: Double(prog.currentTier),
                                        total: Double(ladder.steps.count)
                                    )
                                    .tint(prog.pendingSkillCheckTier != nil ? VulpesTheme.amber : VulpesTheme.emerald)

                                    HStack {
                                        Text("Checkpoint: \(currentStep.targetLabel)")
                                            .font(.caption.monospacedDigit())
                                            .foregroundStyle(VulpesTheme.textSecondary)
                                        Spacer()
                                        if let nextTier = prog.pendingSkillCheckTier {
                                            Text("Skill Check Ready: Tier \(nextTier)")
                                                .font(.caption.weight(.bold))
                                                .foregroundStyle(VulpesTheme.amber)
                                        }
                                    }
                                }
                                .padding(14)
                                .vulpesCard(border: prog.pendingSkillCheckTier != nil ? VulpesTheme.amber : VulpesTheme.border)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(16)
                }
            }
            .background(VulpesTheme.background)
            .navigationTitle("Progressions")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: $inspectedLadder) { ladder in
                LadderDetailSheet(ladder: ladder)
            }
        }
    }

    private func filterChip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.caption.weight(.bold))
                .foregroundStyle(isSelected ? .black : VulpesTheme.textPrimary)
                .padding(.horizontal, 12)
                .frame(height: 36)
                .background(isSelected ? VulpesTheme.emerald : VulpesTheme.surfaceElevated)
                .clipShape(Capsule())
        }
    }
}

private struct LadderDetailSheet: View {
    @Environment(LocalStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let ladder: ExerciseLadder

    var body: some View {
        let prog = store.progress(for: ladder.id)

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    Text(ladder.muscleGroup.rawValue)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(VulpesTheme.emerald)
                        .textCase(.uppercase)

                    Text(ladder.name)
                        .font(.title2.bold())
                        .foregroundStyle(VulpesTheme.textPrimary)

                    Text("Tap any tier to set your active starting level.")
                        .font(.caption)
                        .foregroundStyle(VulpesTheme.textSecondary)
                        .padding(.bottom, 6)

                    ForEach(ladder.steps) { step in
                        let isCurrent = step.tier == prog.currentTier
                        let isUnlocked = step.tier <= prog.currentTier

                        Button {
                            store.setManualTier(ladderId: ladder.id, tier: step.tier)
                        } label: {
                            HStack(spacing: 12) {
                                Text("\(step.tier)")
                                    .font(.headline.monospacedDigit())
                                    .foregroundStyle(isCurrent ? .black : (isUnlocked ? VulpesTheme.emerald : VulpesTheme.textMuted))
                                    .frame(width: 34, height: 34)
                                    .background(isCurrent ? VulpesTheme.emerald : VulpesTheme.surfaceElevated)
                                    .clipShape(Circle())

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(step.name)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(isUnlocked ? VulpesTheme.textPrimary : VulpesTheme.textSecondary)
                                    Text("\(step.targetLabel) • \(step.equipmentNote)")
                                        .font(.caption.monospacedDigit())
                                        .foregroundStyle(VulpesTheme.textSecondary)
                                }

                                Spacer()

                                if isCurrent {
                                    Text("ACTIVE")
                                        .font(.caption2.weight(.bold))
                                        .foregroundStyle(VulpesTheme.emerald)
                                }
                            }
                            .padding(12)
                            .vulpesCard(border: isCurrent ? VulpesTheme.emerald : VulpesTheme.border)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(16)
            }
            .background(VulpesTheme.background)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(VulpesTheme.emerald)
                }
            }
        }
    }
}
