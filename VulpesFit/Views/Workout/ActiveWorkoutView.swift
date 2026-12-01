import SwiftUI

struct ActiveWorkoutView: View {
    @Environment(AppStore.self) private var store

    @State private var blockIndex: Int = 0
    @State private var currentExercises: [PlannedExerciseBlock] = []
    @State private var repsInput: Int = 10
    @State private var weightInput: Double = 0
    @State private var unlockBanner: String?
    @State private var showFinishConfirm: Bool = false

    var body: some View {
        ZStack {
            VulpesTheme.background.ignoresSafeArea()

            VStack(spacing: 0) {
                topBar

                if store.isResting {
                    restTimerBanner
                }

                if let unlockBanner {
                    HStack(spacing: 10) {
                        Image(systemName: "sparkles")
                            .foregroundStyle(.black)
                        Text(unlockBanner)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(.black)
                        Spacer()
                        Button {
                            self.unlockBanner = nil
                        } label: {
                            Image(systemName: "xmark")
                                .foregroundStyle(.black)
                                .frame(width: 32, height: 32)
                        }
                    }
                    .padding(12)
                    .background(VulpesTheme.emerald)
                }

                if let block = currentBlock {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            exerciseHeader(block: block)

                            ExercisePreviewCard(
                                exercise: block.exercise,
                                accentColor: block.kind == .primaryGoal ? VulpesTheme.amber : VulpesTheme.emerald
                            )

                            setLoggerCard(block: block)

                            loggedSetsList(for: block.exercise)
                        }
                        .padding(16)
                    }
                } else {
                    Spacer()
                    Text("Workout Complete!")
                        .font(.title2.bold())
                        .foregroundStyle(VulpesTheme.emerald)
                    Spacer()
                }

                bottomNavigationBar
            }
        }
        .onAppear {
            if let plan = store.activeWorkout, currentExercises.isEmpty {
                currentExercises = plan.blocks
                syncInputsToCurrentBlock()
            }
        }
        .confirmationDialog("Finish Workout?", isPresented: $showFinishConfirm, titleVisibility: .visible) {
            Button("Save & Finish Workout") {
                store.finishWorkout()
            }
            Button("Discard Session", role: .destructive) {
                store.cancelWorkout()
            }
            Button("Keep Training", role: .cancel) {}
        }
    }

    private var currentBlock: PlannedExerciseBlock? {
        currentExercises.indices.contains(blockIndex) ? currentExercises[blockIndex] : nil
    }

    private var topBar: some View {
        HStack {
            Button {
                showFinishConfirm = true
            } label: {
                Image(systemName: "xmark")
                    .font(.headline)
                    .foregroundStyle(VulpesTheme.textPrimary)
                    .frame(width: 44, height: 44)
                    .background(VulpesTheme.surface)
                    .clipShape(Circle())
            }

            Spacer()

            VStack(spacing: 2) {
                Text("Exercise \(min(blockIndex + 1, max(1, currentExercises.count))) of \(currentExercises.count)")
                    .font(.caption.weight(.bold).monospacedDigit())
                    .foregroundStyle(VulpesTheme.textSecondary)
                Text(store.activeWorkout?.title ?? "Workout")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(VulpesTheme.textPrimary)
                    .lineLimit(1)
            }

            Spacer()

            Button {
                store.finishWorkout()
            } label: {
                Text("Finish")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.black)
                    .padding(.horizontal, 14)
                    .frame(height: 44)
                    .background(VulpesTheme.emerald)
                    .clipShape(Capsule())
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(VulpesTheme.surface)
    }

    private var restTimerBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: "timer")
                .font(.title3)
                .foregroundStyle(VulpesTheme.amber)

            VStack(alignment: .leading, spacing: 2) {
                Text("REST TIMER")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(VulpesTheme.amber)
                Text(formattedTime(store.restRemainingSeconds))
                    .font(.title2.weight(.bold).monospacedDigit())
                    .foregroundStyle(VulpesTheme.textPrimary)
            }

            Spacer()

            Button("-15s") { store.adjustRestTimer(by: -15) }
                .font(.caption.weight(.bold).monospacedDigit())
                .foregroundStyle(VulpesTheme.textPrimary)
                .frame(width: 48, height: 44)
                .vulpesCard()

            Button("+15s") { store.adjustRestTimer(by: 15) }
                .font(.caption.weight(.bold).monospacedDigit())
                .foregroundStyle(VulpesTheme.textPrimary)
                .frame(width: 48, height: 44)
                .vulpesCard()

            Button("Skip") { store.stopRestTimer() }
                .font(.caption.weight(.bold))
                .foregroundStyle(.black)
                .padding(.horizontal, 12)
                .frame(height: 44)
                .background(VulpesTheme.amber)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(VulpesTheme.surfaceElevated)
        .overlay(Rectangle().frame(height: 1).foregroundStyle(VulpesTheme.border), alignment: .bottom)
    }

    private func exerciseHeader(block: PlannedExerciseBlock) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(block.kind.rawValue)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(block.kind == .primaryGoal ? VulpesTheme.amber : VulpesTheme.emerald)
                    .textCase(.uppercase)
                Spacer()
                Text("Target: \(block.targetSets) × \(block.targetReps)")
                    .font(.caption.weight(.bold).monospacedDigit())
                    .foregroundStyle(VulpesTheme.textSecondary)
            }

            Text(block.exercise.name)
                .font(.title2.bold())
                .foregroundStyle(VulpesTheme.textPrimary)
        }
    }

    private func setLoggerCard(block: PlannedExerciseBlock) -> some View {
        let loggedCount = store.currentSession?.sets.filter { $0.exerciseId == block.exercise.id }.count ?? 0
        let lastSet = store.currentSession?.sets.last(where: { $0.exerciseId == block.exercise.id })
        let canRegress = (lastSet?.rpe == 10 || (lastSet != nil && lastSet!.reps < block.targetReps)) &&
            ProgressionEngine.regressionExercise(
                for: block.exercise,
                allExercises: store.exercises,
                edges: store.edges,
                equipment: store.activeProfile.availableEquipment
            ) != nil

        return VStack(spacing: 14) {
            HStack {
                Text("Log Set \(loggedCount + 1) of \(block.targetSets)")
                    .font(.headline)
                    .foregroundStyle(VulpesTheme.textPrimary)
                Spacer()
                if canRegress,
                   let reg = ProgressionEngine.regressionExercise(
                    for: block.exercise,
                    allExercises: store.exercises,
                    edges: store.edges,
                    equipment: store.activeProfile.availableEquipment
                   ) {
                    Button {
                        applyRegression(to: reg)
                    } label: {
                        Label("Step Down", systemImage: "arrow.down.circle.fill")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(VulpesTheme.amber)
                            .padding(.horizontal, 10)
                            .frame(height: 36)
                            .background(VulpesTheme.amberDim)
                            .clipShape(Capsule())
                    }
                }
            }

            // Reps & Weight Steppers (44x44pt tap targets)
            HStack(spacing: 14) {
                stepperBox(
                    title: "REPS",
                    valueText: "\(repsInput)",
                    onMinus: { repsInput = max(1, repsInput - 1) },
                    onPlus: { repsInput += 1 }
                )

                if block.exercise.requiredEquipment.contains(.dumbbells) || block.exercise.requiredEquipment.contains(.backpackLoaded) || weightInput > 0 {
                    stepperBox(
                        title: "LOAD (LB)",
                        valueText: "\(Int(weightInput))",
                        onMinus: { weightInput = max(0, weightInput - 5) },
                        onPlus: { weightInput += 5 }
                    )
                }
            }

            // 3-Button Post-Set Effort Selector
            VStack(alignment: .leading, spacing: 6) {
                Text("How did that set feel?")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(VulpesTheme.textSecondary)

                HStack(spacing: 10) {
                    ForEach(EffortRating.allCases, id: \.rawValue) { rating in
                        Button {
                            if let outcome = store.logSet(
                                for: block.exercise,
                                reps: repsInput,
                                weightLbs: weightInput,
                                rpe: rating.rawValue,
                                restSeconds: block.restSeconds
                            ) {
                                if !outcome.newlyUnlockedExercises.isEmpty {
                                    let names = outcome.newlyUnlockedExercises.map(\.name).joined(separator: ", ")
                                    unlockBanner = "Unlocked: \(names)!"
                                } else if let mastered = outcome.masteredExercise {
                                    unlockBanner = "Mastered \(mastered.name)!"
                                }
                            }
                        } label: {
                            VStack(spacing: 2) {
                                Text(rating.title)
                                    .font(.subheadline.weight(.bold))
                                Text(rating.subtitle)
                                    .font(.caption2.monospacedDigit())
                            }
                            .foregroundStyle(rating == .hard ? VulpesTheme.amber : .black)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(effortColor(rating))
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                    }
                }
            }
        }
        .padding(16)
        .vulpesCard()
    }

    private func stepperBox(title: String, valueText: String, onMinus: @escaping () -> Void, onPlus: @escaping () -> Void) -> some View {
        VStack(spacing: 6) {
            Text(title)
                .font(.caption2.weight(.bold))
                .foregroundStyle(VulpesTheme.textSecondary)
            HStack {
                Button(action: onMinus) {
                    Image(systemName: "minus")
                        .font(.headline)
                        .foregroundStyle(VulpesTheme.textPrimary)
                        .frame(width: 44, height: 44)
                        .background(VulpesTheme.surfaceElevated)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                Spacer()
                Text(valueText)
                    .font(.title.weight(.bold).monospacedDigit())
                    .foregroundStyle(VulpesTheme.textPrimary)
                Spacer()
                Button(action: onPlus) {
                    Image(systemName: "plus")
                        .font(.headline)
                        .foregroundStyle(VulpesTheme.textPrimary)
                        .frame(width: 44, height: 44)
                        .background(VulpesTheme.surfaceElevated)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity)
        .background(VulpesTheme.background)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func loggedSetsList(for exercise: Exercise) -> some View {
        let sets = store.currentSession?.sets.filter { $0.exerciseId == exercise.id } ?? []
        return Group {
            if !sets.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Completed Sets")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(VulpesTheme.textSecondary)
                    ForEach(sets) { set in
                        HStack {
                            Text("Set \(set.setNumber)")
                                .font(.subheadline.weight(.semibold).monospacedDigit())
                                .foregroundStyle(VulpesTheme.textPrimary)
                            Spacer()
                            Text("\(set.reps) reps")
                                .font(.subheadline.weight(.bold).monospacedDigit())
                                .foregroundStyle(VulpesTheme.emerald)
                            if set.weightLbs > 0 {
                                Text("@ \(Int(set.weightLbs)) lb")
                                    .font(.caption.monospacedDigit())
                                    .foregroundStyle(VulpesTheme.textSecondary)
                            }
                            Text("RPE \(set.rpe)")
                                .font(.caption.weight(.semibold).monospacedDigit())
                                .foregroundStyle(set.rpe >= 9 ? VulpesTheme.amber : VulpesTheme.textSecondary)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(VulpesTheme.surfaceElevated)
                                .clipShape(Capsule())
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .vulpesCard()
                    }
                }
            }
        }
    }

    private var bottomNavigationBar: some View {
        HStack(spacing: 12) {
            Button {
                if blockIndex > 0 {
                    blockIndex -= 1
                    syncInputsToCurrentBlock()
                }
            } label: {
                Label("Prev", systemImage: "chevron.left")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(blockIndex > 0 ? VulpesTheme.textPrimary : VulpesTheme.textMuted)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .vulpesCard()
            }
            .disabled(blockIndex == 0)

            Button {
                if blockIndex + 1 < currentExercises.count {
                    blockIndex += 1
                    syncInputsToCurrentBlock()
                } else {
                    store.finishWorkout()
                }
            } label: {
                Text(blockIndex + 1 < currentExercises.count ? "Next Exercise" : "Complete Workout")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(VulpesTheme.emerald)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(VulpesTheme.surface)
    }

    private func syncInputsToCurrentBlock() {
        guard let block = currentBlock else { return }
        repsInput = block.targetReps
        weightInput = block.targetWeightLbs
    }

    private func applyRegression(to reg: Exercise) {
        guard let old = currentBlock else { return }
        currentExercises[blockIndex] = PlannedExerciseBlock(
            id: "reg_\(reg.id)",
            kind: old.kind,
            exercise: reg,
            targetSets: reg.masterySets,
            targetReps: reg.masteryReps,
            targetWeightLbs: old.targetWeightLbs,
            restSeconds: old.restSeconds,
            supersetPairName: old.supersetPairName
        )
        syncInputsToCurrentBlock()
        unlockBanner = "Stepped down to \(reg.name) for clean form."
    }

    private func effortColor(_ rating: EffortRating) -> Color {
        switch rating {
        case .easy: return VulpesTheme.emerald
        case .solid: return Color(hex: 0x34D399)
        case .hard: return VulpesTheme.amberDim
        }
    }

    private func formattedTime(_ totalSeconds: Int) -> String {
        let m = totalSeconds / 60
        let s = totalSeconds % 60
        return String(format: "%d:%02d", m, s)
    }
}
