import Foundation

struct ProgressionLogic: Sendable {
    static let skillCheckPassXP = 50
    static let skillCheckAttemptXP = 10
    static let setLoggedXP = 5

    /// Applies Week 1 calibration rating for a ladder, placing the user on an appropriate starting tier.
    static func applyWeek1Placement(
        progress: inout LadderProgress,
        ladder: ExerciseLadder,
        rating: Week1CalibrationRating,
        loggedBest: Int
    ) {
        progress.calibratedInWeek1 = true
        progress.bestPerformance = max(progress.bestPerformance, loggedBest)
        progress.lastUpdated = Date()

        switch rating {
        case .cantDoYet:
            progress.currentTier = max(1, progress.currentTier - 1)
            progress.pendingSkillCheckTier = nil
        case .partialModerate:
            progress.pendingSkillCheckTier = nil
        case .hitTargetCleanly:
            if progress.currentTier < ladder.steps.count {
                progress.currentTier += 1
            }
            progress.pendingSkillCheckTier = nil
        }
    }

    /// Evaluates whether logged sets in the current session hit the checkpoint target for `currentTier`.
    /// If so, queues a Skill Check for `currentTier + 1`.
    static func evaluateCheckpoint(
        progress: inout LadderProgress,
        ladder: ExerciseLadder,
        sessionSets: [LoggedSet]
    ) -> Bool {
        let step = ladder.step(forTier: progress.currentTier)
        let matching = sessionSets.filter { $0.ladderId == ladder.id && $0.tier == progress.currentTier }
        let hitCount = matching.filter { $0.value >= step.checkpointTarget }.count

        if let maxVal = matching.map(\.value).max() {
            progress.bestPerformance = max(progress.bestPerformance, maxVal)
        }

        // Trigger Skill Check once user hits checkpoint target on at least 2 sets (or 1 clean max-effort set if targetSets == 1)
        let requiredSets = max(1, min(2, step.targetSets))
        if hitCount >= requiredSets && progress.currentTier < ladder.steps.count {
            progress.pendingSkillCheckTier = progress.currentTier + 1
            progress.lastUpdated = Date()
            return true
        }
        return false
    }

    /// Resolves a Skill Check on the next harder tier.
    static func resolveSkillCheck(
        progress: inout LadderProgress,
        ladder: ExerciseLadder,
        passed: Bool,
        achievedValue: Int
    ) -> Int {
        let nextTier = progress.pendingSkillCheckTier ?? min(ladder.steps.count, progress.currentTier + 1)
        progress.pendingSkillCheckTier = nil
        progress.lastUpdated = Date()

        if passed {
            progress.currentTier = min(ladder.steps.count, nextTier)
            progress.bestPerformance = max(progress.bestPerformance, achievedValue)
            progress.xp += skillCheckPassXP
            return skillCheckPassXP
        } else {
            // No punishment: stay on current tier and re-test after next checkpoint
            progress.xp += skillCheckAttemptXP
            return skillCheckAttemptXP
        }
    }
}
