import SwiftUI

struct ProgressionsView: View {
    @Environment(LocalStore.self) private var store

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Tap any movement to choose the tier you want to use in your workouts.")
                        .font(.subheadline)
                        .foregroundStyle(VulpesTheme.textSecondary)
                        .padding(.bottom, 4)

                    ForEach(store.ladders) { ladder in
                        let currentIdx = store.tierIndex(for: ladder.id)

                        NavigationLink {
                            LadderDetailView(ladder: ladder)
                        } label: {
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(ladder.name)
                                        .font(.headline)
                                        .foregroundStyle(VulpesTheme.textPrimary)

                                    Text(ladder.exerciseName(at: currentIdx))
                                        .font(.subheadline)
                                        .foregroundStyle(VulpesTheme.accent)
                                        .multilineTextAlignment(.leading)

                                    Text(ladder.targetMuscles)
                                        .font(.caption)
                                        .foregroundStyle(VulpesTheme.textMuted)
                                }

                                Spacer()

                                VStack(alignment: .trailing, spacing: 4) {
                                    Text("\(currentIdx + 1)/\(ladder.tiers.count)")
                                        .font(.subheadline.weight(.bold).monospacedDigit())
                                        .foregroundStyle(VulpesTheme.textPrimary)

                                    Image(systemName: "chevron.right")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(VulpesTheme.textMuted)
                                }
                            }
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .vulpesCard()
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(16)
            }
            .background(VulpesTheme.background)
            .navigationTitle("Progressions")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(VulpesTheme.background, for: .navigationBar)
        }
    }
}

struct LadderDetailView: View {
    @Environment(LocalStore.self) private var store
    let ladder: ExerciseLadder

    var body: some View {
        let selectedIdx = store.tierIndex(for: ladder.id)

        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text(ladder.targetMuscles)
                    .font(.subheadline)
                    .foregroundStyle(VulpesTheme.textSecondary)
                    .padding(.bottom, 6)

                ForEach(Array(ladder.tiers.enumerated()), id: \.offset) { index, name in
                    let isSelected = index == selectedIdx

                    Button {
                        store.setTier(ladderId: ladder.id, index: index)
                    } label: {
                        HStack(spacing: 14) {
                            Text("\(index + 1)")
                                .font(.subheadline.weight(.bold).monospacedDigit())
                                .foregroundStyle(isSelected ? .black : VulpesTheme.textSecondary)
                                .frame(width: 28, height: 28)
                                .background(isSelected ? VulpesTheme.accent : VulpesTheme.surfaceElevated)
                                .clipShape(Circle())

                            Text(name)
                                .font(.body.weight(isSelected ? .semibold : .regular))
                                .foregroundStyle(VulpesTheme.textPrimary)
                                .multilineTextAlignment(.leading)

                            Spacer()

                            if isSelected {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.title3)
                                    .foregroundStyle(VulpesTheme.accent)
                            }
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .vulpesCard(border: isSelected ? VulpesTheme.accent : VulpesTheme.border)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(16)
        }
        .background(VulpesTheme.background)
        .navigationTitle(ladder.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(VulpesTheme.background, for: .navigationBar)
    }
}
