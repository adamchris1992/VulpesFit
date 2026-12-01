import Foundation

struct Pathfinder: Sendable {
    /// Computes the shortest progression path using Dijkstra's algorithm over `progression_edges`,
    /// filtered strictly to exercises supported by `equipment`.
    static func shortestPath(
        from startExerciseIds: Set<String>,
        to targetExerciseId: String,
        exercises: [Exercise],
        edges: [ProgressionEdge],
        equipment: Set<EquipmentItem>
    ) -> [Exercise] {
        let exerciseMap = Dictionary(uniqueKeysWithValues: exercises.map { ($0.id, $0) })
        guard let target = exerciseMap[targetExerciseId],
              target.isAvailable(with: equipment) else {
            return []
        }

        if startExerciseIds.contains(targetExerciseId) {
            return [target]
        }

        // Build adjacency list filtered by active equipment
        var adjacency: [String: [(to: String, weight: Double)]] = [:]
        for edge in edges {
            guard let fromEx = exerciseMap[edge.fromExerciseId],
                  let toEx = exerciseMap[edge.toExerciseId],
                  fromEx.isAvailable(with: equipment),
                  toEx.isAvailable(with: equipment) else {
                continue
            }
            // Prefer direct bodyweight steps slightly over bridges when tied, or equal difficulty delta
            let tierDelta = max(0.25, abs(toEx.difficultyTier - fromEx.difficultyTier))
            let bridgePenalty = edge.edgeType == .dumbbellBridge ? 0.1 : 0.0
            adjacency[edge.fromExerciseId, default: []].append((edge.toExerciseId, tierDelta + bridgePenalty))
        }

        var dist: [String: Double] = [:]
        var prev: [String: String] = [:]
        var unvisited = Set(exercises.filter { $0.isAvailable(with: equipment) }.map(\.id))

        for id in startExerciseIds where unvisited.contains(id) {
            dist[id] = 0.0
        }

        while !unvisited.isEmpty {
            guard let current = unvisited
                .filter({ dist[$0] != nil })
                .min(by: { (dist[$0] ?? .infinity) < (dist[$1] ?? .infinity) }) else {
                break
            }

            if current == targetExerciseId {
                break
            }
            unvisited.remove(current)

            let currentDist = dist[current] ?? .infinity
            for neighbor in adjacency[current] ?? [] where unvisited.contains(neighbor.to) {
                let alt = currentDist + neighbor.weight
                if alt < (dist[neighbor.to] ?? .infinity) {
                    dist[neighbor.to] = alt
                    prev[neighbor.to] = current
                }
            }
        }

        guard dist[targetExerciseId] != nil else {
            return []
        }

        var path: [Exercise] = []
        var cursor: String? = targetExerciseId
        while let id = cursor {
            if let ex = exerciseMap[id] {
                path.append(ex)
            }
            cursor = prev[id]
        }
        return path.reversed()
    }

    /// Finds the highest-tier unlocked exercise in the same movement pattern as the goal,
    /// or falls back to all unlocked exercises.
    static func roadmapForGoal(
        _ goal: FitnessGoal,
        exercises: [Exercise],
        edges: [ProgressionEdge],
        progress: [String: UserNodeProgress],
        equipment: Set<EquipmentItem>
    ) -> [Exercise] {
        let exerciseMap = Dictionary(uniqueKeysWithValues: exercises.map { ($0.id, $0) })
        guard let targetEx = exerciseMap[goal.targetExerciseId] else { return [] }

        let unlockedInPattern = exercises.filter {
            $0.movementPattern == targetEx.movementPattern &&
            !$0.isMobilityDrill &&
            (progress[$0.id]?.isUnlocked ?? false) &&
            $0.isAvailable(with: equipment)
        }

        let startIds: Set<String>
        if let highestUnlocked = unlockedInPattern.max(by: { $0.difficultyTier < $1.difficultyTier }) {
            startIds = [highestUnlocked.id]
        } else {
            let roots = exercises.filter {
                $0.movementPattern == targetEx.movementPattern &&
                !$0.isMobilityDrill &&
                $0.isAvailable(with: equipment)
            }
            if let lowest = roots.min(by: { $0.difficultyTier < $1.difficultyTier }) {
                startIds = [lowest.id]
            } else {
                startIds = []
            }
        }

        return shortestPath(
            from: startIds,
            to: goal.targetExerciseId,
            exercises: exercises,
            edges: edges,
            equipment: equipment
        )
    }
}
