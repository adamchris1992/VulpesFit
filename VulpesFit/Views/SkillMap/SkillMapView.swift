import SwiftUI

struct SkillMapView: View {
    @Environment(AppStore.self) private var store

    @State private var selectedPattern: MovementPattern? = nil
    @State private var inspectedExercise: Exercise?
    @State private var zoomScale: CGFloat = 1.0
    @State private var lastZoomScale: CGFloat = 1.0
    @State private var panOffset: CGSize = .zero
    @State private var lastPanOffset: CGSize = .zero

    private let patternsOrder: [MovementPattern] = [
        .horizontalPush, .verticalPush, .horizontalPull, .verticalPull, .squat, .hinge, .core
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                patternFilterBar
                legendBar

                GeometryReader { geo in
                    let layout = computeLayout(in: geo.size)
                    ZStack {
                        VulpesTheme.background

                        // Interactive Canvas + Node Overlay
                        ZStack(alignment: .topLeading) {
                            Canvas { context, _ in
                                for edge in store.edges {
                                    guard let fromPt = layout[edge.fromExerciseId],
                                          let toPt = layout[edge.toExerciseId] else { continue }
                                    var path = Path()
                                    path.move(to: fromPt)
                                    let midY = (fromPt.y + toPt.y) * 0.5
                                    path.addCurve(
                                        to: toPt,
                                        control1: CGPoint(x: fromPt.x, y: midY),
                                        control2: CGPoint(x: toPt.x, y: midY)
                                    )

                                    let isGoalEdge = isOnActiveGoalPath(edge.fromExerciseId) && isOnActiveGoalPath(edge.toExerciseId)
                                    let color = isGoalEdge ? VulpesTheme.amber : VulpesTheme.border
                                    let style = edge.edgeType == .dumbbellBridge
                                        ? StrokeStyle(lineWidth: isGoalEdge ? 3 : 1.5, dash: [6, 4])
                                        : StrokeStyle(lineWidth: isGoalEdge ? 3 : 2)
                                    context.stroke(path, with: .color(color), style: style)
                                }
                            }
                            .frame(width: canvasWidth, height: canvasHeight)

                            ForEach(displayedExercises) { ex in
                                if let pos = layout[ex.id] {
                                    nodeView(for: ex)
                                        .position(pos)
                                }
                            }
                        }
                        .frame(width: canvasWidth, height: canvasHeight)
                        .scaleEffect(zoomScale)
                        .offset(panOffset)
                        .gesture(
                            DragGesture()
                                .onChanged { value in
                                    panOffset = CGSize(
                                        width: lastPanOffset.width + value.translation.width,
                                        height: lastPanOffset.height + value.translation.height
                                    )
                                }
                                .onEnded { _ in
                                    lastPanOffset = panOffset
                                }
                        )
                        .simultaneousGesture(
                            MagnifyGesture()
                                .onChanged { value in
                                    zoomScale = min(2.0, max(0.55, lastZoomScale * value.magnification))
                                }
                                .onEnded { _ in
                                    lastZoomScale = zoomScale
                                }
                        )
                    }
                    .clipped()
                }
            }
            .background(VulpesTheme.background)
            .navigationTitle("Skill Map")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Reset View") {
                        withAnimation(.spring(duration: 0.3)) {
                            zoomScale = 1.0
                            lastZoomScale = 1.0
                            panOffset = .zero
                            lastPanOffset = .zero
                        }
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(VulpesTheme.emerald)
                }
            }
            .sheet(item: $inspectedExercise) { ex in
                ExerciseInspectSheet(exercise: ex)
            }
        }
    }

    private var patternFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                filterChip(title: "All", isSelected: selectedPattern == nil) {
                    selectedPattern = nil
                }
                ForEach(patternsOrder) { pattern in
                    filterChip(title: pattern.shortName, isSelected: selectedPattern == pattern) {
                        selectedPattern = pattern
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
        .background(VulpesTheme.surface)
    }

    private var legendBar: some View {
        HStack(spacing: 16) {
            legendItem(color: VulpesTheme.emerald, label: "Unlocked")
            legendItem(color: VulpesTheme.amber, label: "Goal Path")
            legendItem(color: VulpesTheme.slate, label: "Locked")
            Spacer()
            Text("Pinch & Drag")
                .font(.caption2)
                .foregroundStyle(VulpesTheme.textMuted)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 6)
        .background(VulpesTheme.surfaceElevated)
    }

    private func legendItem(color: Color, label: String) -> some View {
        HStack(spacing: 5) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(label)
                .font(.caption2.weight(.medium))
                .foregroundStyle(VulpesTheme.textSecondary)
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

    private var displayedExercises: [Exercise] {
        store.exercises.filter { !$0.isMobilityDrill && (selectedPattern == nil || $0.movementPattern == selectedPattern) }
    }

    private var activePatterns: [MovementPattern] {
        if let selectedPattern { return [selectedPattern] }
        return patternsOrder
    }

    private var canvasWidth: CGFloat {
        CGFloat(max(1, activePatterns.count)) * 185 + 80
    }

    private var canvasHeight: CGFloat { 920 }

    private func computeLayout(in size: CGSize) -> [String: CGPoint] {
        var map: [String: CGPoint] = [:]
        let colWidth: CGFloat = 185
        for (colIdx, pattern) in activePatterns.enumerated() {
            let group = displayedExercises
                .filter { $0.movementPattern == pattern }
                .sorted { $0.difficultyTier < $1.difficultyTier }
            for (rowIdx, ex) in group.enumerated() {
                let x = CGFloat(colIdx) * colWidth + 110
                let y = CGFloat(rowIdx) * 115 + 80
                map[ex.id] = CGPoint(x: x, y: y)
            }
        }
        return map
    }

    private func isOnActiveGoalPath(_ exerciseId: String) -> Bool {
        store.activeGoalRoadmap.contains { $0.id == exerciseId }
    }

    private func nodeView(for ex: Exercise) -> some View {
        let prog = store.nodeProgress[ex.id]
        let unlocked = prog?.isUnlocked ?? false
        let mastered = prog?.isMastered ?? false
        let onGoalPath = isOnActiveGoalPath(ex.id)
        let gearOk = ex.isAvailable(with: store.activeProfile.availableEquipment)

        let borderColor: Color = onGoalPath ? VulpesTheme.amber : (unlocked ? VulpesTheme.emerald : VulpesTheme.slateDim)
        let badgeColor: Color = mastered ? VulpesTheme.emerald : (onGoalPath ? VulpesTheme.amber : (unlocked ? VulpesTheme.emeraldDim : VulpesTheme.surfaceElevated))

        return Button {
            inspectedExercise = ex
        } label: {
            VStack(spacing: 4) {
                HStack(spacing: 4) {
                    Text(String(format: "T%.1f", ex.difficultyTier))
                        .font(.caption2.weight(.bold).monospacedDigit())
                        .foregroundStyle(mastered ? .black : (onGoalPath ? VulpesTheme.amber : VulpesTheme.textSecondary))
                    Spacer()
                    if mastered {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.caption2)
                            .foregroundStyle(.black)
                    } else if !gearOk {
                        Image(systemName: "wrench.and.screwdriver")
                            .font(.caption2)
                            .foregroundStyle(VulpesTheme.textMuted)
                    }
                }
                Text(ex.name)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(mastered ? .black : (unlocked || onGoalPath ? VulpesTheme.textPrimary : VulpesTheme.textMuted))
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(10)
            .frame(width: 150, height: 68)
            .background(mastered ? VulpesTheme.emerald : badgeColor.opacity(unlocked ? 1.0 : 0.7))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(borderColor, lineWidth: onGoalPath ? 2 : 1)
            )
        }
        .buttonStyle(.plain)
    }
}

private struct ExerciseInspectSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let exercise: Exercise

    var body: some View {
        let prog = store.nodeProgress[exercise.id]
        let unlocked = prog?.isUnlocked ?? false
        let mastered = prog?.isMastered ?? false

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Text(exercise.movementPattern.displayName)
                            .font(.caption.weight(.bold))
                            .foregroundStyle(VulpesTheme.emerald)
                            .textCase(.uppercase)
                        Spacer()
                        Text(String(format: "Tier %.1f", exercise.difficultyTier))
                            .font(.caption.weight(.bold).monospacedDigit())
                            .foregroundStyle(VulpesTheme.textSecondary)
                    }

                    Text(exercise.name)
                        .font(.title2.bold())
                        .foregroundStyle(VulpesTheme.textPrimary)

                    ExercisePreviewCard(exercise: exercise)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Mastery Criteria")
                            .font(.headline)
                            .foregroundStyle(VulpesTheme.textPrimary)
                        Text("\(exercise.masterySets) sets × \(exercise.masteryReps) reps at RPE ≤ \(exercise.masteryMaxRPE)")
                            .font(.subheadline.monospacedDigit())
                            .foregroundStyle(VulpesTheme.textSecondary)

                        Text("Required Equipment")
                            .font(.headline)
                            .foregroundStyle(VulpesTheme.textPrimary)
                            .padding(.top, 4)

                        HStack {
                            ForEach(exercise.requiredEquipment) { item in
                                Label(item.displayName, systemImage: item.iconName)
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(VulpesTheme.textPrimary)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .vulpesCard()
                            }
                        }
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .vulpesCard()

                    if !unlocked {
                        Button {
                            var p = prog ?? UserNodeProgress(
                                exerciseId: exercise.id,
                                isUnlocked: true,
                                isMastered: false,
                                bestReps: 0,
                                bestWeightLbs: 0,
                                unlockedAt: Date(),
                                masteredAt: nil
                            )
                            p.isUnlocked = true
                            p.unlockedAt = Date()
                            try? store.database.saveNodeProgress(p)
                            store.reloadAll()
                            dismiss()
                        } label: {
                            Text("Unlock Manually")
                                .font(.headline)
                                .foregroundStyle(.black)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(VulpesTheme.emerald)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                    } else if mastered {
                        Label("Mastered", systemImage: "checkmark.seal.fill")
                            .font(.headline)
                            .foregroundStyle(VulpesTheme.emerald)
                    }
                }
                .padding(20)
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
