import SwiftUI

struct GoalsAndGearView: View {
    @Environment(AppStore.self) private var store

    @State private var showNewGoalSheet: Bool = false
    @State private var newDumbbellWeight: String = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    // Equipment Profile Switcher
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Equipment Profiles")
                            .font(.headline)
                            .foregroundStyle(VulpesTheme.textPrimary)

                        HStack(spacing: 10) {
                            ForEach(store.profiles) { profile in
                                Button {
                                    store.selectProfile(profile)
                                } label: {
                                    HStack {
                                        Image(systemName: profile.isActive ? "checkmark.circle.fill" : "circle")
                                        Text(profile.name)
                                            .font(.subheadline.weight(.semibold))
                                    }
                                    .foregroundStyle(profile.isActive ? .black : VulpesTheme.textPrimary)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 46)
                                    .background(profile.isActive ? VulpesTheme.emerald : VulpesTheme.surface)
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .strokeBorder(VulpesTheme.border, lineWidth: 1)
                                    )
                                }
                            }
                        }

                        // Toggle Household Surfaces & Gear for Active Profile
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                            ForEach(EquipmentItem.allCases.filter { $0 != .none }) { item in
                                let isOn = store.activeProfile.availableEquipment.contains(item)
                                Button {
                                    var updated = store.activeProfile
                                    if isOn {
                                        updated.availableEquipment.remove(item)
                                    } else {
                                        updated.availableEquipment.insert(item)
                                    }
                                    store.saveProfile(updated)
                                } label: {
                                    HStack(spacing: 8) {
                                        Image(systemName: item.iconName)
                                            .foregroundStyle(isOn ? VulpesTheme.emerald : VulpesTheme.textMuted)
                                        Text(item.displayName)
                                            .font(.caption.weight(.semibold))
                                            .foregroundStyle(VulpesTheme.textPrimary)
                                            .lineLimit(1)
                                        Spacer()
                                    }
                                    .padding(.horizontal, 12)
                                    .frame(height: 44)
                                    .vulpesCard(border: isOn ? VulpesTheme.emerald : VulpesTheme.border)
                                }
                            }
                        }

                        if store.activeProfile.availableEquipment.contains(.dumbbells) {
                            dumbbellWeightsSection
                        }
                    }

                    // Milestone Goals
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Milestone Goals")
                                .font(.headline)
                                .foregroundStyle(VulpesTheme.textPrimary)
                            Spacer()
                            Button {
                                showNewGoalSheet = true
                            } label: {
                                Label("New Goal", systemImage: "plus")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(.black)
                                    .padding(.horizontal, 12)
                                    .frame(height: 36)
                                    .background(VulpesTheme.amber)
                                    .clipShape(Capsule())
                            }
                        }

                        ForEach(store.goals) { goal in
                            goalCard(goal)
                        }
                    }
                }
                .padding(16)
            }
            .background(VulpesTheme.background)
            .navigationTitle("Goals & Gear")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showNewGoalSheet) {
                NewGoalSheet()
            }
        }
    }

    private var dumbbellWeightsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Available Dumbbell Weights (lb)")
                .font(.caption.weight(.bold))
                .foregroundStyle(VulpesTheme.textSecondary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(store.activeProfile.dumbbellWeightsLbs.sorted(), id: \.self) { weight in
                        HStack(spacing: 4) {
                            Text("\(Int(weight)) lb")
                                .font(.caption.weight(.bold).monospacedDigit())
                            Button {
                                var updated = store.activeProfile
                                updated.dumbbellWeightsLbs.removeAll { $0 == weight }
                                store.saveProfile(updated)
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.caption2)
                                    .foregroundStyle(VulpesTheme.textMuted)
                            }
                        }
                        .foregroundStyle(VulpesTheme.textPrimary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .vulpesCard()
                    }

                    HStack(spacing: 4) {
                        TextField("lb", text: $newDumbbellWeight)
                            .keyboardType(.numberPad)
                            .frame(width: 44)
                            .foregroundStyle(VulpesTheme.textPrimary)
                        Button("Add") {
                            if let val = Double(newDumbbellWeight), val > 0 {
                                var updated = store.activeProfile
                                if !updated.dumbbellWeightsLbs.contains(val) {
                                    updated.dumbbellWeightsLbs.append(val)
                                    store.saveProfile(updated)
                                }
                                newDumbbellWeight = ""
                            }
                        }
                        .font(.caption.weight(.bold))
                        .foregroundStyle(VulpesTheme.emerald)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .vulpesCard()
                }
            }
        }
        .padding(12)
        .vulpesCard()
    }

    private func goalCard(_ goal: FitnessGoal) -> some View {
        let roadmap = Pathfinder.roadmapForGoal(
            goal,
            exercises: store.exercises,
            edges: store.edges,
            progress: store.nodeProgress,
            equipment: store.activeProfile.availableEquipment
        )

        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(goal.title)
                        .font(.headline)
                        .foregroundStyle(VulpesTheme.textPrimary)
                    Text("\(goal.targetReps) reps" + (goal.targetWeightLbs > 0 ? " @ \(Int(goal.targetWeightLbs)) lb" : ""))
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(VulpesTheme.textSecondary)
                }
                Spacer()
                if goal.isActive {
                    Text("ACTIVE")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.black)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(VulpesTheme.amber)
                        .clipShape(Capsule())
                } else {
                    Button("Set Active") {
                        store.selectGoal(goal)
                    }
                    .font(.caption.weight(.bold))
                    .foregroundStyle(VulpesTheme.emerald)
                    .frame(height: 36)
                }
            }

            if roadmap.isEmpty {
                Text("Unavailable with current space gear — enable required gear above.")
                    .font(.caption)
                    .foregroundStyle(VulpesTheme.crimson)
            } else {
                Text("Path: " + roadmap.map(\.name).joined(separator: " → "))
                    .font(.caption)
                    .foregroundStyle(VulpesTheme.textSecondary)
            }
        }
        .padding(14)
        .vulpesCard(border: goal.isActive ? VulpesTheme.amber : VulpesTheme.border)
    }
}

private struct NewGoalSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var selectedExerciseId: String = "full_pushup"
    @State private var targetReps: Int = 10
    @State private var targetWeight: Double = 0
    @State private var customTitle: String = ""

    var body: some View {
        let candidates = store.exercises.filter { !$0.isMobilityDrill }

        NavigationStack {
            Form {
                Section("Target Exercise") {
                    Picker("Exercise", selection: $selectedExerciseId) {
                        ForEach(candidates) { ex in
                            Text(ex.name).tag(ex.id)
                        }
                    }
                }

                Section("Target Metrics") {
                    Stepper("Target Reps: \(targetReps)", value: $targetReps, in: 1...50)
                    Stepper("Target Load: \(Int(targetWeight)) lb", value: $targetWeight, in: 0...200, step: 5)
                    TextField("Goal Title (optional)", text: $customTitle)
                }
            }
            .scrollContentBackground(.hidden)
            .background(VulpesTheme.background)
            .navigationTitle("New Milestone Goal")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if let ex = candidates.first(where: { $0.id == selectedExerciseId }) {
                            let title = customTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                ? "\(targetReps) \(ex.name)"
                                : customTitle
                            store.createGoal(
                                title: title,
                                targetExercise: ex,
                                targetReps: targetReps,
                                targetWeightLbs: targetWeight
                            )
                        }
                        dismiss()
                    }
                    .foregroundStyle(VulpesTheme.emerald)
                }
            }
        }
    }
}
