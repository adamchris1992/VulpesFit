import SwiftUI

/// Non-anatomical 2-frame workout preview component alternating between
/// `{exercise_id}_start` and `{exercise_id}_end` on a 1.2-second cross-fade loop,
/// paired with a scannable 2-Line Quick Cue Strip beneath.
struct ExercisePreviewCard: View {
    let exercise: Exercise
    var accentColor: Color = VulpesTheme.emerald

    @State private var showEndFrame: Bool = false
    @State private var isPlaying: Bool = true

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ZStack(alignment: .topTrailing) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(VulpesTheme.background)

                    frameView(isEnd: false)
                        .opacity(showEndFrame ? 0 : 1)

                    frameView(isEnd: true)
                        .opacity(showEndFrame ? 1 : 0)
                }
                .frame(height: 156)
                .animation(.easeInOut(duration: 0.45), value: showEndFrame)

                HStack(spacing: 8) {
                    Text(showEndFrame ? "END" : "START")
                        .font(.caption2.weight(.bold).monospacedDigit())
                        .foregroundStyle(VulpesTheme.textSecondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(VulpesTheme.surfaceElevated)
                        .clipShape(Capsule())

                    Button {
                        isPlaying.toggle()
                    } label: {
                        Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(VulpesTheme.textPrimary)
                            .frame(width: 44, height: 44)
                            .background(VulpesTheme.surfaceElevated.opacity(0.9))
                            .clipShape(Circle())
                    }
                    .accessibilityLabel(isPlaying ? "Pause exercise preview" : "Play exercise preview")
                }
                .padding(8)
            }

            // 2-Line Quick Cue Strip
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top, spacing: 8) {
                    Text("MOVE")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(accentColor)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(accentColor.opacity(0.16))
                        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                    Text(exercise.cueMove)
                        .font(.subheadline)
                        .foregroundStyle(VulpesTheme.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                HStack(alignment: .top, spacing: 8) {
                    Text("WATCH")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(VulpesTheme.amber)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(VulpesTheme.amberDim)
                        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                    Text(exercise.cueMistake)
                        .font(.subheadline)
                        .foregroundStyle(VulpesTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(14)
        .vulpesCard()
        .task(id: isPlaying) {
            guard isPlaying else { return }
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1.2))
                guard !Task.isCancelled else { break }
                showEndFrame.toggle()
            }
        }
    }

    @ViewBuilder
    private func frameView(isEnd: Bool) -> some View {
        let name = isEnd ? exercise.endImageName : exercise.startImageName
        if let uiImage = ExerciseAssetProvider.loadBundledImage(named: name) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFit()
                .padding(12)
        } else {
            ExerciseVectorPoseView(
                pattern: exercise.movementPattern,
                isEndFrame: isEnd,
                accentColor: accentColor
            )
        }
    }
}
