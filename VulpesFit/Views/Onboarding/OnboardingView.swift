import SwiftUI

struct OnboardingView: View {
    @Environment(AppStore.self) private var store

    @State private var step: Int = 0
    @State private var selectedProfileId: String = "profile_living_room"
    @State private var customEquipment: Set<EquipmentItem> = EquipmentProfile.livingRoomDefault.availableEquipment
    @State private var patternIndex: Int = 0
    @State private var currentTierIndex: Int = 0
    @State private var unlockedIds: Set<String> = []

    private let calibrationPatterns: [MovementPattern] = [
        .horizontalPush, .horizontalPull, .squat, .hinge, .core
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                VulpesTheme.background.ignoresSafeArea()

                if step == 0 {
                    welcomeStep
                } else if step == 1 {
                    gearStep
                } else {
                    calibrationStep
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var welcomeStep: some View {
        VStack(alignment: .leading, spacing: 24) {
            Spacer()

            VStack(alignment: .leading, spacing: 12) {
                Label("100% Local & Offline", systemImage: "lock.shield.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(VulpesTheme.emerald)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(VulpesTheme.emeraldDim)
                    .clipShape(Capsule())

                Text("VulpesFit")
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .foregroundStyle(VulpesTheme.textPrimary)

                Text("Zero accounts. Zero network calls. Build calisthenics & household-gear strength with an adaptive progression graph stored solely on your device.")
                    .font(.body)
                    .foregroundStyle(VulpesTheme.textSecondary)
            }

            VStack(spacing: 12) {
                featureRow(icon: "point.3.connected.trianglepath.dotted", title: "Skill Progression Graph", desc: "Unlock movements step-by-step from wall push-ups to strict pull-ups.")
                featureRow(icon: "chair.fill", title: "Household Gear Ready", desc: "Uses walls, chairs, tables, doorframes, or dumbbells you already own.")
                featureRow(icon: "heart.fill", title: "Private HealthKit Sync", desc: "Optionally logs workouts locally to Apple Health.")
            }

            Spacer()

            Button {
                withAnimation { step = 1 }
            } label: {
                Text("Set Up Your Space")
                    .font(.headline)
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(VulpesTheme.emerald)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
        .padding(24)
    }

    private var gearStep: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Step 1: Your Training Space")
                    .font(.title2.bold())
                    .foregroundStyle(VulpesTheme.textPrimary)

                Text("Pick a starter profile and toggle the household surfaces or gear available here.")
                    .font(.subheadline)
                    .foregroundStyle(VulpesTheme.textSecondary)

                HStack(spacing: 12) {
                    ForEach(store.profiles) { profile in
                        Button {
                            selectedProfileId = profile.id
                            customEquipment = profile.availableEquipment
                        } label: {
                            Text(profile.name)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(selectedProfileId == profile.id ? .black : VulpesTheme.textPrimary)
                                .frame(maxWidth: .infinity)
                                .frame(height: 44)
                                .background(selectedProfileId == profile.id ? VulpesTheme.emerald : VulpesTheme.surface)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .strokeBorder(VulpesTheme.border, lineWidth: 1)
                                )
                        }
                    }
                }

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    ForEach(EquipmentItem.allCases.filter { $0 != .none }) { item in
                        let isOn = customEquipment.contains(item)
                        Button {
                            if isOn {
                                customEquipment.remove(item)
                            } else {
                                customEquipment.insert(item)
                            }
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: item.iconName)
                                    .foregroundStyle(isOn ? VulpesTheme.emerald : VulpesTheme.textMuted)
                                Text(item.displayName)
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(VulpesTheme.textPrimary)
                                    .lineLimit(1)
                                Spacer()
                            }
                            .padding(.horizontal, 12)
                            .frame(height: 48)
                            .vulpesCard(border: isOn ? VulpesTheme.emerald : VulpesTheme.border)
                        }
                    }
                }

                Button {
                    if var profile = store.profiles.first(where: { $0.id == selectedProfileId }) {
                        profile.availableEquipment = customEquipment.union([.none])
                        profile.isActive = true
                        store.saveProfile(profile)
                    }
                    // Pre-unlock tier 1.0 nodes
                    for ex in store.exercises where ex.difficultyTier <= 1.5 {
                        unlockedIds.insert(ex.id)
                    }
                    withAnimation { step = 2 }
                } label: {
                    Text("Continue to Baseline Check")
                        .font(.headline)
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(VulpesTheme.emerald)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .padding(.top, 8)
            }
            .padding(24)
        }
    }

    private var calibrationStep: some View {
        let pattern = calibrationPatterns[patternIndex]
        let candidates = store.exercises
            .filter { $0.movementPattern == pattern && !$0.isMobilityDrill && $0.isAvailable(with: customEquipment.union([.none])) }
            .sorted { $0.difficultyTier < $1.difficultyTier }

        let currentEx = candidates[safe: currentTierIndex] ?? candidates.first

        return VStack(alignment: .leading, spacing: 20) {
            HStack {
                Text("Baseline Check (\(patternIndex + 1)/\(calibrationPatterns.count))")
                    .font(.headline)
                    .foregroundStyle(VulpesTheme.amber)
                Spacer()
                Button("Skip") {
                    finishOnboarding()
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(VulpesTheme.textSecondary)
                .frame(minWidth: 44, minHeight: 44)
            }

            if let ex = currentEx {
                Text(pattern.displayName)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(VulpesTheme.textSecondary)
                    .textCase(.uppercase)

                Text(ex.name)
                    .font(.title2.bold())
                    .foregroundStyle(VulpesTheme.textPrimary)

                ExercisePreviewCard(exercise: ex, accentColor: VulpesTheme.amber)

                Text("Can you perform 10 clean reps of this movement with good form?")
                    .font(.headline)
                    .foregroundStyle(VulpesTheme.textPrimary)

                VStack(spacing: 10) {
                    Button {
                        // Can do 10 clean reps -> unlock and step up if another tier exists
                        unlockedIds.insert(ex.id)
                        if currentTierIndex + 1 < candidates.count {
                            currentTierIndex += 1
                        } else {
                            advancePattern()
                        }
                    } label: {
                        Text("Yes — 10+ Clean Reps (Step Up)")
                            .font(.headline)
                            .foregroundStyle(.black)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(VulpesTheme.emerald)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }

                    Button {
                        // 4-8 clean reps -> ideal starting working node!
                        unlockedIds.insert(ex.id)
                        advancePattern()
                    } label: {
                        Text("I Can Do 4–8 Clean Reps (Start Here)")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(VulpesTheme.textPrimary)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .vulpesCard(border: VulpesTheme.amber)
                    }

                    Button {
                        // Too hard -> keep previous unlocked and move on
                        advancePattern()
                    } label: {
                        Text("Too Hard Right Now")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(VulpesTheme.textSecondary)
                            .frame(maxWidth: .infinity)
                            .frame(height: 44)
                    }
                }
            } else {
                Spacer()
                Button("Next Pattern") { advancePattern() }
                    .buttonStyle(.borderedProminent)
            }

            Spacer()
        }
        .padding(24)
    }

    private func advancePattern() {
        if patternIndex + 1 < calibrationPatterns.count {
            patternIndex += 1
            currentTierIndex = 0
        } else {
            finishOnboarding()
        }
    }

    private func finishOnboarding() {
        store.completeCalibration(unlockedExerciseIds: unlockedIds)
    }

    private func featureRow(icon: String, title: String, desc: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(VulpesTheme.emerald)
                .frame(width: 32)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(VulpesTheme.textPrimary)
                Text(desc)
                    .font(.caption)
                    .foregroundStyle(VulpesTheme.textSecondary)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .vulpesCard()
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
