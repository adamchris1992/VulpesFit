import SwiftUI

struct ActiveWorkoutView: View {
    @Environment(LocalStore.self) private var store

    @State private var ladderIndex: Int = 0
    @State private var valueInput: Int = 10
    @State private var skillCheckAlertText: String?
    @State private var showFinishConfirm: Bool = false

    private var ladders: [ExerciseLadder] {
        MasterCatalog.ladders(for: store.activeWorkoutDay, includeBonus: store.activeIncludeBonusLadders)
    }

    private var currentLadder: ExerciseLadder? {
        ladders.indices.contains(ladderIndex) ? ladders[ladderIndex] : nil
    }

    var body: some View {
        ZStack {
            VulpesTheme.background.ignoresSafeArea()

            VStack(spacing: 0) {
                topBar

                if store.isResting {
                    restTimerBar
                }

                if let banner = skillCheckAlertText {
                    HStack {
                        Image(systemName: "star.fill")
                            .foregroundStyle(.black)
                        Text(banner)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(.black)
                        Spacer()
                        Button {
                            skillCheckAlertText = nil
                        } label: {
                            Image(systemName: "xmark")
                                .foregroundStyle(.black)
                                .frame(width: 32, height: 32)
                        }
                    }
                    .padding(12)
                    .background(VulpesTheme.amber)
                }

                if let ladder = currentLadder {
                    let prog = store.progress(for: ladder.id)
                    let step = ladder.step(forTier: prog.currentTier)

                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            // Exercise Header
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(ladder.muscleGroup.rawValue.uppercased())
                                        .font(.caption.weight(.bold))
                                        .foregroundStyle(VulpesTheme.emerald)
                                    Spacer()
                                    Text("Tier \(prog.currentTier) of \(ladder.steps.count)")
                                        .font(.caption.weight(.bold).monospacedDigit())
                                        .foregroundStyle(VulpesTheme.textSecondary)
                                }

                                Text(step.name)
                                    .font(.title2.bold())
                                    .foregroundStyle(VulpesTheme.textPrimary)

                                HStack(spacing: 12) {
                                    Label(step.equipmentNote, systemImage: "figure.strengthtraining.traditional")
                                    Label("Target: \(step.targetLabel)", systemImage: "target")
                                }
                                .font(.caption)
                                .foregroundStyle(VulpesTheme.textSecondary)
                            }

                            // Previous Session Reference
                            if let lastVal = store.lastSessionPerformance(for: ladder.id, tier: prog.currentTier) {
                                HStack {
                                    Image(systemName: "clock.arrow.circlepath")
                                        .foregroundStyle(VulpesTheme.emerald)
                                    Text("Last session best: \(lastVal) \(step.trackingType.unitLabel)")
                                        .font(.subheadline.weight(.medium).monospacedDigit())
                                        .foregroundStyle(VulpesTheme.textPrimary)
                                    Spacer()
                                }
                                .padding(12)
                                .vulpesCard()
                            }

                            // Dedicated Skill Check Card (when eligible)
                            if let nextTier = prog.pendingSkillCheckTier {
                                skillCheckCard(ladder: ladder, nextTier: nextTier)
                            }

                            // Quick Set Logger
                            setLoggerCard(ladder: ladder, step: step, prog: prog)

                            // Week 1 Placement Quick Calibration
                            if store.state.isWeek1PlacementActive {
                                week1CalibrationCard(ladder: ladder, step: step, prog: prog)
                            }

                            // Logged Sets for Current Movement
                            loggedSetsList(for: ladder, step: step)
                        }
                        .padding(16)
                    }
                } else {
                    Spacer()
                    Text("No movements in this workout.")
                        .foregroundStyle(VulpesTheme.textSecondary)
                    Spacer()
                }

                bottomBar
            }
        }
        .onAppear {
            syncInputToCurrentLadder()
        }
        .confirmationDialog("Finish \(store.activeWorkoutDay.title)?", isPresented: $showFinishConfirm, titleVisibility: .visible) {
            Button("Save & Finish") { store.finishWorkout() }
            Button("Discard Workout", role: .destructive) { store.cancelWorkout() }
            Button("Keep Training", role: .cancel) {}
        }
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
                    .background(VulpesTheme.surfaceElevated)
                    .clipShape(Circle())
            }

            Spacer()

            VStack(spacing: 2) {
                Text("\(store.activeWorkoutDay.title) • \(ladderIndex + 1)/\(max(1, ladders.count))")
                    .font(.caption.weight(.bold).monospacedDigit())
                    .foregroundStyle(VulpesTheme.textSecondary)
                Text(currentLadder?.name ?? "")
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

    private var restTimerBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "timer")
                .foregroundStyle(VulpesTheme.amber)
            Text("REST")
                .font(.caption.weight(.bold))
                .foregroundStyle(VulpesTheme.amber)
            Text(formattedTime(store.restRemainingSeconds))
                .font(.title3.weight(.bold).monospacedDigit())
                .foregroundStyle(VulpesTheme.textPrimary)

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
        .padding(.vertical, 8)
        .background(VulpesTheme.surfaceElevated)
    }

    private func skillCheckCard(ladder: ExerciseLadder, nextTier: Int) -> some View {
        let nextStep = ladder.step(forTier: nextTier)
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("SKILL CHECK UNLOCKED", systemImage: "star.circle.fill")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(VulpesTheme.amber)
                Spacer()
                Text("Tier \(nextTier)")
                    .font(.caption.weight(.bold).monospacedDigit())
                    .foregroundStyle(VulpesTheme.amber)
            }

            Text("Test \(nextStep.name)")
                .font(.headline)
                .foregroundStyle(VulpesTheme.textPrimary)

            Text("Try 1 clean set of \(nextStep.checkpointTarget) \(nextStep.trackingType.unitLabel). Pass to graduate (+50 XP)!")
                .font(.caption)
                .foregroundStyle(VulpesTheme.textSecondary)

            HStack(spacing: 10) {
                Button {
                    store.resolveSkillCheck(ladderId: ladder.id, passed: true, achievedValue: nextStep.checkpointTarget)
                    syncInputToCurrentLadder()
                    skillCheckAlertText = "Graduated to \(nextStep.name)! +50 XP"
                } label: {
                    Text("Pass — Graduate!")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 46)
                        .background(VulpesTheme.emerald)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }

                Button {
                    store.resolveSkillCheck(ladderId: ladder.id, passed: false, achievedValue: valueInput)
                    skillCheckAlertText = "No worries! Keep building here—we'll re-test at the next checkpoint."
                } label: {
                    Text("Not Ready Yet")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(VulpesTheme.amber)
                        .frame(maxWidth: .infinity)
                        .frame(height: 46)
                        .vulpesCard(border: VulpesTheme.amber)
                }
            }
        }
        .padding(14)
        .vulpesCard(border: VulpesTheme.amber)
    }

    private func setLoggerCard(ladder: ExerciseLadder, step: ExerciseStep, prog: LadderProgress) -> some View {
        let setsCount = store.activeSessionSets.filter { $0.ladderId == ladder.id && $0.tier == prog.currentTier }.count

        return VStack(spacing: 14) {
            HStack {
                Text("Set \(setsCount + 1) of \(step.targetSets)")
                    .font(.headline)
                    .foregroundStyle(VulpesTheme.textPrimary)
                Spacer()
                Text("Checkpoint: \(step.checkpointTarget) \(step.trackingType.unitLabel)")
                    .font(.caption.weight(.semibold).monospacedDigit())
                    .foregroundStyle(VulpesTheme.amber)
            }

            // Large 44pt+ Stepper
            HStack(spacing: 16) {
                Button {
                    valueInput = max(1, valueInput - (step.trackingType == .seconds ? 5 : 1))
                } label: {
                    Image(systemName: "minus")
                        .font(.title2.bold())
                        .foregroundStyle(VulpesTheme.textPrimary)
                        .frame(width: 60, height: 54)
                        .background(VulpesTheme.surfaceElevated)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }

                Spacer()

                VStack(spacing: 2) {
                    Text("\(valueInput)")
                        .font(.system(size: 40, weight: .bold, design: .rounded).monospacedDigit())
                        .foregroundStyle(VulpesTheme.textPrimary)
                    Text(step.trackingType.unitLabel.uppercased())
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(VulpesTheme.textSecondary)
                }

                Spacer()

                Button {
                    valueInput += (step.trackingType == .seconds ? 5 : 1)
                } label: {
                    Image(systemName: "plus")
                        .font(.title2.bold())
                        .foregroundStyle(VulpesTheme.textPrimary)
                        .frame(width: 60, height: 54)
                        .background(VulpesTheme.surfaceElevated)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
            }

            Button {
                let triggered = store.logSet(ladderId: ladder.id, value: valueInput)
                if triggered {
                    skillCheckAlertText = "Checkpoint hit! Skill Check unlocked for Tier \(prog.currentTier + 1)."
                }
            } label: {
                Text("Log Set (+\(ProgressionLogic.setLoggedXP) XP)")
                    .font(.headline)
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(VulpesTheme.emerald)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
        .padding(16)
        .vulpesCard()
    }

    private func week1CalibrationCard(ladder: ExerciseLadder, step: ExerciseStep, prog: LadderProgress) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("WEEK 1 PLACEMENT")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(VulpesTheme.amber)
                Spacer()
                if prog.calibratedInWeek1 {
                    Label("Calibrated", systemImage: "checkmark.circle.fill")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(VulpesTheme.emerald)
                }
            }

            Text("How did \(step.name) feel?")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(VulpesTheme.textPrimary)

            HStack(spacing: 8) {
                ForEach(Week1CalibrationRating.allCases, id: \.rawValue) { rating in
                    Button {
                        store.submitWeek1Calibration(
                            ladderId: ladder.id,
                            rating: rating,
                            loggedValue: valueInput
                        )
                        syncInputToCurrentLadder()
                    } label: {
                        Text(rating.rawValue)
                            .font(.caption2.weight(.bold))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(VulpesTheme.textPrimary)
                            .frame(maxWidth: .infinity)
                            .frame(height: 46)
                            .padding(.horizontal, 4)
                            .vulpesCard(border: rating == .hitTargetCleanly ? VulpesTheme.emerald : VulpesTheme.border)
                    }
                }
            }
        }
        .padding(14)
        .vulpesCard(border: VulpesTheme.amber.opacity(0.4))
    }

    private func loggedSetsList(for ladder: ExerciseLadder, step: ExerciseStep) -> some View {
        let sets = store.activeSessionSets.filter { $0.ladderId == ladder.id }
        return Group {
            if !sets.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Logged This Session")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(VulpesTheme.textSecondary)
                    ForEach(Array(sets.enumerated()), id: \.element.id) { idx, set in
                        HStack {
                            Text("Set \(idx + 1) • Tier \(set.tier)")
                                .font(.subheadline.weight(.semibold).monospacedDigit())
                                .foregroundStyle(VulpesTheme.textPrimary)
                            Spacer()
                            Text("\(set.value) \(step.trackingType.unitLabel)")
                                .font(.subheadline.weight(.bold).monospacedDigit())
                                .foregroundStyle(VulpesTheme.emerald)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .vulpesCard()
                    }
                }
            }
        }
    }

    private var bottomBar: some View {
        HStack(spacing: 12) {
            Button {
                if ladderIndex > 0 {
                    ladderIndex -= 1
                    syncInputToCurrentLadder()
                }
            } label: {
                Label("Prev", systemImage: "chevron.left")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(ladderIndex > 0 ? VulpesTheme.textPrimary : VulpesTheme.textMuted)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .vulpesCard()
            }
            .disabled(ladderIndex == 0)

            Button {
                if ladderIndex + 1 < ladders.count {
                    ladderIndex += 1
                    syncInputToCurrentLadder()
                } else {
                    store.finishWorkout()
                }
            } label: {
                Text(ladderIndex + 1 < ladders.count ? "Next Movement" : "Complete Workout")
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

    private func syncInputToCurrentLadder() {
        guard let ladder = currentLadder else { return }
        let prog = store.progress(for: ladder.id)
        let step = ladder.step(forTier: prog.currentTier)
        valueInput = step.checkpointTarget
    }

    private func formattedTime(_ seconds: Int) -> String {
        String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}
