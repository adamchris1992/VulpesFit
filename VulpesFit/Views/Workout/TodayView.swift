import SwiftUI

struct TodayView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        let plan = store.todayPlan
        let roadmap = store.activeGoalRoadmap
        let masteredOnPath = roadmap.filter { store.nodeProgress[$0.id]?.isMastered ?? false }.count

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    // Active Space Header
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("TODAY'S SESSION")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(VulpesTheme.emerald)
                            Text(plan.title)
                                .font(.title2.bold())
                                .foregroundStyle(VulpesTheme.textPrimary)
                        }
                        Spacer()
                        Label(store.activeProfile.name, systemImage: "house.fill")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(VulpesTheme.textSecondary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .vulpesCard()
                    }

                    // Active Goal Progress Bar
                    if let goal = store.activeGoal {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Label("Active Goal", systemImage: "flag.fill")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(VulpesTheme.amber)
                                Spacer()
                                Text("\(masteredOnPath)/\(max(1, roadmap.count)) steps")
                                    .font(.caption.weight(.semibold).monospacedDigit())
                                    .foregroundStyle(VulpesTheme.textSecondary)
                            }

                            Text(goal.title)
                                .font(.headline)
                                .foregroundStyle(VulpesTheme.textPrimary)

                            ProgressView(
                                value: Double(masteredOnPath),
                                total: Double(max(1, roadmap.count))
                            )
                            .tint(VulpesTheme.amber)

                            if !roadmap.isEmpty {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 6) {
                                        ForEach(roadmap) { node in
                                            let unlocked = store.nodeProgress[node.id]?.isUnlocked ?? false
                                            let mastered = store.nodeProgress[node.id]?.isMastered ?? false
                                            Text(node.name)
                                                .font(.caption2.weight(.medium))
                                                .foregroundStyle(mastered ? .black : (unlocked ? VulpesTheme.amber : VulpesTheme.textMuted))
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 4)
                                                .background(mastered ? VulpesTheme.emerald : (unlocked ? VulpesTheme.amberDim : VulpesTheme.surfaceElevated))
                                                .clipShape(Capsule())
                                        }
                                    }
                                }
                            }
                        }
                        .padding(16)
                        .vulpesCard(border: VulpesTheme.amber.opacity(0.4))
                    }

                    // Instant Start Workout CTA
                    Button {
                        store.startTodayWorkout()
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Start Workout")
                                    .font(.title3.bold())
                                Text("~\(plan.estimatedMinutes) min • \(plan.blocks.count) exercises")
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

                    // Planned Session Breakdown
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Session Plan")
                            .font(.headline)
                            .foregroundStyle(VulpesTheme.textPrimary)

                        ForEach(plan.blocks) { block in
                            HStack(spacing: 12) {
                                Circle()
                                    .fill(color(for: block.kind).opacity(0.2))
                                    .frame(width: 36, height: 36)
                                    .overlay(
                                        Image(systemName: icon(for: block.kind))
                                            .font(.caption.bold())
                                            .foregroundStyle(color(for: block.kind))
                                    )

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(block.kind.rawValue)
                                        .font(.caption2.weight(.bold))
                                        .foregroundStyle(color(for: block.kind))
                                        .textCase(.uppercase)
                                    Text(block.exercise.name)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(VulpesTheme.textPrimary)
                                }

                                Spacer()

                                VStack(alignment: .trailing, spacing: 2) {
                                    Text("\(block.targetSets) × \(block.targetReps)")
                                        .font(.subheadline.weight(.bold).monospacedDigit())
                                        .foregroundStyle(VulpesTheme.textPrimary)
                                    if block.targetWeightLbs > 0 {
                                        Text("\(Int(block.targetWeightLbs)) lb")
                                            .font(.caption2.monospacedDigit())
                                            .foregroundStyle(VulpesTheme.textSecondary)
                                    }
                                }
                            }
                            .padding(14)
                            .vulpesCard()
                        }
                    }

                    // Muscle Readiness Summary
                    readinessCard
                }
                .padding(16)
            }
            .background(VulpesTheme.background)
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var readinessCard: some View {
        let fatigue = store.muscleFatigue
        let keyMuscles: [MuscleGroup] = [.chest, .lats, .frontDelts, .quads, .hamstrings, .core]
        return VStack(alignment: .leading, spacing: 10) {
            Text("Recovery & Fatigue (7-Day Decay)")
                .font(.headline)
                .foregroundStyle(VulpesTheme.textPrimary)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(keyMuscles) { muscle in
                    let f = fatigue[muscle] ?? 0.0
                    let readiness = Int((1.0 - f) * 100)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(muscle.displayName)
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(VulpesTheme.textSecondary)
                        Text("\(readiness)%")
                            .font(.subheadline.weight(.bold).monospacedDigit())
                            .foregroundStyle(readiness > 75 ? VulpesTheme.emerald : VulpesTheme.amber)
                    }
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .vulpesCard()
                }
            }
        }
    }

    private func color(for kind: SessionBlockKind) -> Color {
        switch kind {
        case .jointPrep: return VulpesTheme.textSecondary
        case .primaryGoal: return VulpesTheme.amber
        case .antagonistSuperset: return VulpesTheme.emerald
        case .accessoryFinisher: return Color(hex: 0x38BDF8)
        }
    }

    private func icon(for kind: SessionBlockKind) -> String {
        switch kind {
        case .jointPrep: return "figure.flexibility"
        case .primaryGoal: return "flag.fill"
        case .antagonistSuperset: return "arrow.left.arrow.right"
        case .accessoryFinisher: return "bolt.fill"
        }
    }
}
