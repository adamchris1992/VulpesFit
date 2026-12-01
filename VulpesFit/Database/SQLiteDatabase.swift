import Foundation
import SQLite3

private let SQLITE_TRANSIENT = unsafeBitCast(-1, to: sqlite3_destructor_type.self)

enum SQLiteDatabaseError: LocalizedError {
    case openFailed(String)
    case prepareFailed(String)
    case stepFailed(String)
    case invalidBackupFile(String)

    var errorDescription: String? {
        switch self {
        case .openFailed(let msg): return "Failed to open SQLite database: \(msg)"
        case .prepareFailed(let msg): return "SQLite prepare error: \(msg)"
        case .stepFailed(let msg): return "SQLite execution error: \(msg)"
        case .invalidBackupFile(let msg): return "Invalid backup file: \(msg)"
        }
    }
}

final class SQLiteDatabase: @unchecked Sendable {
    let databaseURL: URL
    private var db: OpaquePointer?
    private let lock = NSLock()
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    static func defaultDatabaseURL() throws -> URL {
        let appSupport = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let folder = appSupport.appendingPathComponent("VulpesFit", isDirectory: true)
        if !FileManager.default.fileExists(atPath: folder.path) {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        }
        return folder.appendingPathComponent("workouts.sqlite")
    }

    init(databaseURL: URL? = nil) throws {
        if let url = databaseURL {
            self.databaseURL = url
        } else {
            self.databaseURL = try Self.defaultDatabaseURL()
        }
        try open()
        try createSchema()
        try seedIfNeeded()
    }

    deinit {
        lock.lock()
        if let db {
            sqlite3_close_v2(db)
            self.db = nil
        }
        lock.unlock()
    }

    private func open() throws {
        lock.lock()
        defer { lock.unlock() }
        var handle: OpaquePointer?
        let flags = SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE | SQLITE_OPEN_FULLMUTEX
        let result = sqlite3_open_v2(databaseURL.path, &handle, flags, nil)
        guard result == SQLITE_OK, let handle else {
            let err = handle.flatMap { String(cString: sqlite3_errmsg($0)) } ?? "Unknown error"
            if let handle { sqlite3_close_v2(handle) }
            throw SQLiteDatabaseError.openFailed(err)
        }
        self.db = handle
        sqlite3_exec(handle, "PRAGMA foreign_keys = ON;", nil, nil, nil)
    }

    private func close() {
        lock.lock()
        defer { lock.unlock() }
        if let db {
            sqlite3_close_v2(db)
            self.db = nil
        }
    }

    private func execute(_ sql: String) throws {
        guard let db else { throw SQLiteDatabaseError.openFailed("Database closed") }
        var errMsg: UnsafeMutablePointer<CChar>?
        let rc = sqlite3_exec(db, sql, nil, nil, &errMsg)
        if rc != SQLITE_OK {
            let msg = errMsg.map { String(cString: $0) } ?? "SQL error \(rc)"
            sqlite3_free(errMsg)
            throw SQLiteDatabaseError.stepFailed(msg)
        }
    }

    private func createSchema() throws {
        lock.lock()
        defer { lock.unlock() }

        let schema = """
        CREATE TABLE IF NOT EXISTS exercises (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            movement_pattern TEXT NOT NULL,
            difficulty_tier REAL NOT NULL,
            primary_muscles TEXT NOT NULL,
            required_equipment TEXT NOT NULL,
            mastery_sets INTEGER NOT NULL,
            mastery_reps INTEGER NOT NULL,
            mastery_max_rpe INTEGER NOT NULL,
            cue_move TEXT NOT NULL,
            cue_mistake TEXT NOT NULL,
            start_image_name TEXT NOT NULL,
            end_image_name TEXT NOT NULL,
            is_mobility_drill INTEGER NOT NULL DEFAULT 0
        );

        CREATE TABLE IF NOT EXISTS progression_edges (
            from_exercise_id TEXT NOT NULL,
            to_exercise_id TEXT NOT NULL,
            edge_type TEXT NOT NULL,
            PRIMARY KEY (from_exercise_id, to_exercise_id),
            FOREIGN KEY (from_exercise_id) REFERENCES exercises(id) ON DELETE CASCADE,
            FOREIGN KEY (to_exercise_id) REFERENCES exercises(id) ON DELETE CASCADE
        );

        CREATE TABLE IF NOT EXISTS equipment_profiles (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            available_equipment TEXT NOT NULL,
            dumbbell_weights_lbs TEXT NOT NULL,
            is_active INTEGER NOT NULL DEFAULT 0
        );

        CREATE TABLE IF NOT EXISTS goals (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            target_exercise_id TEXT NOT NULL,
            target_reps INTEGER NOT NULL,
            target_weight_lbs REAL NOT NULL,
            is_active INTEGER NOT NULL DEFAULT 0,
            is_completed INTEGER NOT NULL DEFAULT 0,
            created_at REAL NOT NULL
        );

        CREATE TABLE IF NOT EXISTS user_node_progress (
            exercise_id TEXT PRIMARY KEY,
            is_unlocked INTEGER NOT NULL DEFAULT 0,
            is_mastered INTEGER NOT NULL DEFAULT 0,
            best_reps INTEGER NOT NULL DEFAULT 0,
            best_weight_lbs REAL NOT NULL DEFAULT 0,
            unlocked_at REAL,
            mastered_at REAL
        );

        CREATE TABLE IF NOT EXISTS workout_sessions (
            id TEXT PRIMARY KEY,
            started_at REAL NOT NULL,
            completed_at REAL,
            duration_seconds INTEGER NOT NULL DEFAULT 0,
            focus_patterns TEXT NOT NULL,
            estimated_calories REAL NOT NULL DEFAULT 0,
            notes TEXT NOT NULL DEFAULT ''
        );

        CREATE TABLE IF NOT EXISTS logged_sets (
            id TEXT PRIMARY KEY,
            session_id TEXT NOT NULL,
            exercise_id TEXT NOT NULL,
            set_number INTEGER NOT NULL,
            reps INTEGER NOT NULL,
            weight_lbs REAL NOT NULL,
            rpe INTEGER NOT NULL,
            timestamp REAL NOT NULL,
            FOREIGN KEY (session_id) REFERENCES workout_sessions(id) ON DELETE CASCADE
        );

        CREATE TABLE IF NOT EXISTS app_metadata (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
        );
        """
        try execute(schema)
    }

    private func seedIfNeeded() throws {
        let count = try countRows(in: "exercises")
        if count == 0 {
            try seedCatalog()
        }
        let profileCount = try countRows(in: "equipment_profiles")
        if profileCount == 0 {
            try saveEquipmentProfile(.livingRoomDefault)
            try saveEquipmentProfile(.bedroomDefault)
        }
        let goalCount = try countRows(in: "goals")
        if goalCount == 0 {
            for goal in SeedCatalog.defaultGoals() {
                try saveGoal(goal)
            }
        }
        let progressCount = try countRows(in: "user_node_progress")
        if progressCount == 0 {
            // Unlock tier 1.0 starter exercises by default so graph is immediately usable
            for ex in SeedCatalog.exercises where ex.difficultyTier <= 1.5 {
                let progress = UserNodeProgress(
                    exerciseId: ex.id,
                    isUnlocked: true,
                    isMastered: false,
                    bestReps: 0,
                    bestWeightLbs: 0,
                    unlockedAt: Date(),
                    masteredAt: nil
                )
                try saveNodeProgress(progress)
            }
        }
    }

    private func countRows(in table: String) throws -> Int {
        lock.lock()
        defer { lock.unlock() }
        guard let db else { throw SQLiteDatabaseError.openFailed("Database closed") }
        var stmt: OpaquePointer?
        let sql = "SELECT COUNT(*) FROM \(table);"
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else {
            throw SQLiteDatabaseError.prepareFailed(String(cString: sqlite3_errmsg(db)))
        }
        defer { sqlite3_finalize(stmt) }
        if sqlite3_step(stmt) == SQLITE_ROW {
            return Int(sqlite3_column_int(stmt, 0))
        }
        return 0
    }

    private func seedCatalog() throws {
        lock.lock()
        defer { lock.unlock() }
        guard let db else { throw SQLiteDatabaseError.openFailed("Database closed") }
        try execute("BEGIN TRANSACTION;")
        do {
            let exSQL = """
            INSERT OR REPLACE INTO exercises
            (id, name, movement_pattern, difficulty_tier, primary_muscles, required_equipment, mastery_sets, mastery_reps, mastery_max_rpe, cue_move, cue_mistake, start_image_name, end_image_name, is_mobility_drill)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?);
            """
            var stmt: OpaquePointer?
            guard sqlite3_prepare_v2(db, exSQL, -1, &stmt, nil) == SQLITE_OK else {
                throw SQLiteDatabaseError.prepareFailed(String(cString: sqlite3_errmsg(db)))
            }
            defer { sqlite3_finalize(stmt) }

            for ex in SeedCatalog.exercises {
                sqlite3_reset(stmt)
                sqlite3_clear_bindings(stmt)
                let musclesMap = Dictionary(uniqueKeysWithValues: ex.primaryMuscles.map { ($0.key.rawValue, $0.value) })
                let musclesJSON = String(data: try encoder.encode(musclesMap), encoding: .utf8) ?? "{}"
                let equipJSON = String(data: try encoder.encode(ex.requiredEquipment.map(\.rawValue)), encoding: .utf8) ?? "[]"

                sqlite3_bind_text(stmt, 1, ex.id, -1, SQLITE_TRANSIENT)
                sqlite3_bind_text(stmt, 2, ex.name, -1, SQLITE_TRANSIENT)
                sqlite3_bind_text(stmt, 3, ex.movementPattern.rawValue, -1, SQLITE_TRANSIENT)
                sqlite3_bind_double(stmt, 4, ex.difficultyTier)
                sqlite3_bind_text(stmt, 5, musclesJSON, -1, SQLITE_TRANSIENT)
                sqlite3_bind_text(stmt, 6, equipJSON, -1, SQLITE_TRANSIENT)
                sqlite3_bind_int(stmt, 7, Int32(ex.masterySets))
                sqlite3_bind_int(stmt, 8, Int32(ex.masteryReps))
                sqlite3_bind_int(stmt, 9, Int32(ex.masteryMaxRPE))
                sqlite3_bind_text(stmt, 10, ex.cueMove, -1, SQLITE_TRANSIENT)
                sqlite3_bind_text(stmt, 11, ex.cueMistake, -1, SQLITE_TRANSIENT)
                sqlite3_bind_text(stmt, 12, ex.startImageName, -1, SQLITE_TRANSIENT)
                sqlite3_bind_text(stmt, 13, ex.endImageName, -1, SQLITE_TRANSIENT)
                sqlite3_bind_int(stmt, 14, ex.isMobilityDrill ? 1 : 0)

                guard sqlite3_step(stmt) == SQLITE_DONE else {
                    throw SQLiteDatabaseError.stepFailed(String(cString: sqlite3_errmsg(db)))
                }
            }

            let edgeSQL = "INSERT OR REPLACE INTO progression_edges (from_exercise_id, to_exercise_id, edge_type) VALUES (?, ?, ?);"
            var edgeStmt: OpaquePointer?
            guard sqlite3_prepare_v2(db, edgeSQL, -1, &edgeStmt, nil) == SQLITE_OK else {
                throw SQLiteDatabaseError.prepareFailed(String(cString: sqlite3_errmsg(db)))
            }
            defer { sqlite3_finalize(edgeStmt) }

            for edge in SeedCatalog.edges {
                sqlite3_reset(edgeStmt)
                sqlite3_clear_bindings(edgeStmt)
                sqlite3_bind_text(edgeStmt, 1, edge.fromExerciseId, -1, SQLITE_TRANSIENT)
                sqlite3_bind_text(edgeStmt, 2, edge.toExerciseId, -1, SQLITE_TRANSIENT)
                sqlite3_bind_text(edgeStmt, 3, edge.edgeType.rawValue, -1, SQLITE_TRANSIENT)
                guard sqlite3_step(edgeStmt) == SQLITE_DONE else {
                    throw SQLiteDatabaseError.stepFailed(String(cString: sqlite3_errmsg(db)))
                }
            }
            try execute("COMMIT;")
        } catch {
            try? execute("ROLLBACK;")
            throw error
        }
    }

    // MARK: - Queries: Exercises & Edges

    func fetchExercises() throws -> [Exercise] {
        lock.lock()
        defer { lock.unlock() }
        guard let db else { throw SQLiteDatabaseError.openFailed("Database closed") }
        let sql = """
        SELECT id, name, movement_pattern, difficulty_tier, primary_muscles, required_equipment,
               mastery_sets, mastery_reps, mastery_max_rpe, cue_move, cue_mistake,
               start_image_name, end_image_name, is_mobility_drill
        FROM exercises ORDER BY difficulty_tier ASC, name ASC;
        """
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else {
            throw SQLiteDatabaseError.prepareFailed(String(cString: sqlite3_errmsg(db)))
        }
        defer { sqlite3_finalize(stmt) }

        var results: [Exercise] = []
        while sqlite3_step(stmt) == SQLITE_ROW {
            let id = String(cString: sqlite3_column_text(stmt, 0))
            let name = String(cString: sqlite3_column_text(stmt, 1))
            let patternRaw = String(cString: sqlite3_column_text(stmt, 2))
            let tier = sqlite3_column_double(stmt, 3)
            let musclesStr = String(cString: sqlite3_column_text(stmt, 4))
            let equipStr = String(cString: sqlite3_column_text(stmt, 5))
            let masterySets = Int(sqlite3_column_int(stmt, 6))
            let masteryReps = Int(sqlite3_column_int(stmt, 7))
            let masteryRPE = Int(sqlite3_column_int(stmt, 8))
            let cueMove = String(cString: sqlite3_column_text(stmt, 9))
            let cueMistake = String(cString: sqlite3_column_text(stmt, 10))
            let startImg = String(cString: sqlite3_column_text(stmt, 11))
            let endImg = String(cString: sqlite3_column_text(stmt, 12))
            let isMobility = sqlite3_column_int(stmt, 13) == 1

            let rawMuscles = (try? decoder.decode([String: Double].self, from: Data(musclesStr.utf8))) ?? [:]
            var muscles: [MuscleGroup: Double] = [:]
            for (k, v) in rawMuscles {
                if let mg = MuscleGroup(rawValue: k) { muscles[mg] = v }
            }
            let rawEquip = (try? decoder.decode([String].self, from: Data(equipStr.utf8))) ?? []
            let equip = rawEquip.compactMap { EquipmentItem(rawValue: $0) }
            let pattern = MovementPattern(rawValue: patternRaw) ?? .horizontalPush

            results.append(Exercise(
                id: id,
                name: name,
                movementPattern: pattern,
                difficultyTier: tier,
                primaryMuscles: muscles,
                requiredEquipment: equip,
                masterySets: masterySets,
                masteryReps: masteryReps,
                masteryMaxRPE: masteryRPE,
                cueMove: cueMove,
                cueMistake: cueMistake,
                startImageName: startImg,
                endImageName: endImg,
                isMobilityDrill: isMobility
            ))
        }
        return results
    }

    func fetchEdges() throws -> [ProgressionEdge] {
        lock.lock()
        defer { lock.unlock() }
        guard let db else { throw SQLiteDatabaseError.openFailed("Database closed") }
        let sql = "SELECT from_exercise_id, to_exercise_id, edge_type FROM progression_edges;"
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else {
            throw SQLiteDatabaseError.prepareFailed(String(cString: sqlite3_errmsg(db)))
        }
        defer { sqlite3_finalize(stmt) }
        var edges: [ProgressionEdge] = []
        while sqlite3_step(stmt) == SQLITE_ROW {
            let fromId = String(cString: sqlite3_column_text(stmt, 0))
            let toId = String(cString: sqlite3_column_text(stmt, 1))
            let typeRaw = String(cString: sqlite3_column_text(stmt, 2))
            edges.append(ProgressionEdge(
                fromExerciseId: fromId,
                toExerciseId: toId,
                edgeType: EdgeType(rawValue: typeRaw) ?? .bodyweightStep
            ))
        }
        return edges
    }

    // MARK: - Equipment Profiles

    func fetchEquipmentProfiles() throws -> [EquipmentProfile] {
        lock.lock()
        defer { lock.unlock() }
        guard let db else { throw SQLiteDatabaseError.openFailed("Database closed") }
        let sql = "SELECT id, name, available_equipment, dumbbell_weights_lbs, is_active FROM equipment_profiles;"
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else {
            throw SQLiteDatabaseError.prepareFailed(String(cString: sqlite3_errmsg(db)))
        }
        defer { sqlite3_finalize(stmt) }

        var profiles: [EquipmentProfile] = []
        while sqlite3_step(stmt) == SQLITE_ROW {
            let id = String(cString: sqlite3_column_text(stmt, 0))
            let name = String(cString: sqlite3_column_text(stmt, 1))
            let equipStr = String(cString: sqlite3_column_text(stmt, 2))
            let weightsStr = String(cString: sqlite3_column_text(stmt, 3))
            let isActive = sqlite3_column_int(stmt, 4) == 1
            let equipRaw = (try? decoder.decode([String].self, from: Data(equipStr.utf8))) ?? []
            let equipSet = Set(equipRaw.compactMap { EquipmentItem(rawValue: $0) })
            let weights = (try? decoder.decode([Double].self, from: Data(weightsStr.utf8))) ?? []
            profiles.append(EquipmentProfile(
                id: id,
                name: name,
                availableEquipment: equipSet,
                dumbbellWeightsLbs: weights,
                isActive: isActive
            ))
        }
        return profiles
    }

    func saveEquipmentProfile(_ profile: EquipmentProfile) throws {
        lock.lock()
        defer { lock.unlock() }
        guard let db else { throw SQLiteDatabaseError.openFailed("Database closed") }
        if profile.isActive {
            try execute("UPDATE equipment_profiles SET is_active = 0;")
        }
        let sql = """
        INSERT OR REPLACE INTO equipment_profiles (id, name, available_equipment, dumbbell_weights_lbs, is_active)
        VALUES (?, ?, ?, ?, ?);
        """
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else {
            throw SQLiteDatabaseError.prepareFailed(String(cString: sqlite3_errmsg(db)))
        }
        defer { sqlite3_finalize(stmt) }
        let equipJSON = String(data: try encoder.encode(profile.availableEquipment.map(\.rawValue)), encoding: .utf8) ?? "[]"
        let weightsJSON = String(data: try encoder.encode(profile.dumbbellWeightsLbs), encoding: .utf8) ?? "[]"
        sqlite3_bind_text(stmt, 1, profile.id, -1, SQLITE_TRANSIENT)
        sqlite3_bind_text(stmt, 2, profile.name, -1, SQLITE_TRANSIENT)
        sqlite3_bind_text(stmt, 3, equipJSON, -1, SQLITE_TRANSIENT)
        sqlite3_bind_text(stmt, 4, weightsJSON, -1, SQLITE_TRANSIENT)
        sqlite3_bind_int(stmt, 5, profile.isActive ? 1 : 0)
        guard sqlite3_step(stmt) == SQLITE_DONE else {
            throw SQLiteDatabaseError.stepFailed(String(cString: sqlite3_errmsg(db)))
        }
    }

    // MARK: - Goals

    func fetchGoals() throws -> [FitnessGoal] {
        lock.lock()
        defer { lock.unlock() }
        guard let db else { throw SQLiteDatabaseError.openFailed("Database closed") }
        let sql = "SELECT id, title, target_exercise_id, target_reps, target_weight_lbs, is_active, is_completed, created_at FROM goals ORDER BY created_at ASC;"
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else {
            throw SQLiteDatabaseError.prepareFailed(String(cString: sqlite3_errmsg(db)))
        }
        defer { sqlite3_finalize(stmt) }
        var goals: [FitnessGoal] = []
        while sqlite3_step(stmt) == SQLITE_ROW {
            goals.append(FitnessGoal(
                id: String(cString: sqlite3_column_text(stmt, 0)),
                title: String(cString: sqlite3_column_text(stmt, 1)),
                targetExerciseId: String(cString: sqlite3_column_text(stmt, 2)),
                targetReps: Int(sqlite3_column_int(stmt, 3)),
                targetWeightLbs: sqlite3_column_double(stmt, 4),
                isActive: sqlite3_column_int(stmt, 5) == 1,
                isCompleted: sqlite3_column_int(stmt, 6) == 1,
                createdAt: Date(timeIntervalSince1970: sqlite3_column_double(stmt, 7))
            ))
        }
        return goals
    }

    func saveGoal(_ goal: FitnessGoal) throws {
        lock.lock()
        defer { lock.unlock() }
        guard let db else { throw SQLiteDatabaseError.openFailed("Database closed") }
        if goal.isActive {
            try execute("UPDATE goals SET is_active = 0;")
        }
        let sql = """
        INSERT OR REPLACE INTO goals (id, title, target_exercise_id, target_reps, target_weight_lbs, is_active, is_completed, created_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?);
        """
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else {
            throw SQLiteDatabaseError.prepareFailed(String(cString: sqlite3_errmsg(db)))
        }
        defer { sqlite3_finalize(stmt) }
        sqlite3_bind_text(stmt, 1, goal.id, -1, SQLITE_TRANSIENT)
        sqlite3_bind_text(stmt, 2, goal.title, -1, SQLITE_TRANSIENT)
        sqlite3_bind_text(stmt, 3, goal.targetExerciseId, -1, SQLITE_TRANSIENT)
        sqlite3_bind_int(stmt, 4, Int32(goal.targetReps))
        sqlite3_bind_double(stmt, 5, goal.targetWeightLbs)
        sqlite3_bind_int(stmt, 6, goal.isActive ? 1 : 0)
        sqlite3_bind_int(stmt, 7, goal.isCompleted ? 1 : 0)
        sqlite3_bind_double(stmt, 8, goal.createdAt.timeIntervalSince1970)
        guard sqlite3_step(stmt) == SQLITE_DONE else {
            throw SQLiteDatabaseError.stepFailed(String(cString: sqlite3_errmsg(db)))
        }
    }

    func deleteGoal(id: String) throws {
        lock.lock()
        defer { lock.unlock() }
        guard let db else { throw SQLiteDatabaseError.openFailed("Database closed") }
        let sql = "DELETE FROM goals WHERE id = ?;"
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else {
            throw SQLiteDatabaseError.prepareFailed(String(cString: sqlite3_errmsg(db)))
        }
        defer { sqlite3_finalize(stmt) }
        sqlite3_bind_text(stmt, 1, id, -1, SQLITE_TRANSIENT)
        guard sqlite3_step(stmt) == SQLITE_DONE else {
            throw SQLiteDatabaseError.stepFailed(String(cString: sqlite3_errmsg(db)))
        }
    }

    // MARK: - User Node Progress

    func fetchNodeProgress() throws -> [UserNodeProgress] {
        lock.lock()
        defer { lock.unlock() }
        guard let db else { throw SQLiteDatabaseError.openFailed("Database closed") }
        let sql = "SELECT exercise_id, is_unlocked, is_mastered, best_reps, best_weight_lbs, unlocked_at, mastered_at FROM user_node_progress;"
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else {
            throw SQLiteDatabaseError.prepareFailed(String(cString: sqlite3_errmsg(db)))
        }
        defer { sqlite3_finalize(stmt) }
        var list: [UserNodeProgress] = []
        while sqlite3_step(stmt) == SQLITE_ROW {
            let unlockedAt = sqlite3_column_type(stmt, 5) == SQLITE_NULL ? nil : Date(timeIntervalSince1970: sqlite3_column_double(stmt, 5))
            let masteredAt = sqlite3_column_type(stmt, 6) == SQLITE_NULL ? nil : Date(timeIntervalSince1970: sqlite3_column_double(stmt, 6))
            list.append(UserNodeProgress(
                exerciseId: String(cString: sqlite3_column_text(stmt, 0)),
                isUnlocked: sqlite3_column_int(stmt, 1) == 1,
                isMastered: sqlite3_column_int(stmt, 2) == 1,
                bestReps: Int(sqlite3_column_int(stmt, 3)),
                bestWeightLbs: sqlite3_column_double(stmt, 4),
                unlockedAt: unlockedAt,
                masteredAt: masteredAt
            ))
        }
        return list
    }

    func saveNodeProgress(_ progress: UserNodeProgress) throws {
        lock.lock()
        defer { lock.unlock() }
        guard let db else { throw SQLiteDatabaseError.openFailed("Database closed") }
        let sql = """
        INSERT OR REPLACE INTO user_node_progress (exercise_id, is_unlocked, is_mastered, best_reps, best_weight_lbs, unlocked_at, mastered_at)
        VALUES (?, ?, ?, ?, ?, ?, ?);
        """
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else {
            throw SQLiteDatabaseError.prepareFailed(String(cString: sqlite3_errmsg(db)))
        }
        defer { sqlite3_finalize(stmt) }
        sqlite3_bind_text(stmt, 1, progress.exerciseId, -1, SQLITE_TRANSIENT)
        sqlite3_bind_int(stmt, 2, progress.isUnlocked ? 1 : 0)
        sqlite3_bind_int(stmt, 3, progress.isMastered ? 1 : 0)
        sqlite3_bind_int(stmt, 4, Int32(progress.bestReps))
        sqlite3_bind_double(stmt, 5, progress.bestWeightLbs)
        if let u = progress.unlockedAt {
            sqlite3_bind_double(stmt, 6, u.timeIntervalSince1970)
        } else {
            sqlite3_bind_null(stmt, 6)
        }
        if let m = progress.masteredAt {
            sqlite3_bind_double(stmt, 7, m.timeIntervalSince1970)
        } else {
            sqlite3_bind_null(stmt, 7)
        }
        guard sqlite3_step(stmt) == SQLITE_DONE else {
            throw SQLiteDatabaseError.stepFailed(String(cString: sqlite3_errmsg(db)))
        }
    }

    // MARK: - Workout Sessions & Logged Sets

    func fetchWorkoutSessions() throws -> [WorkoutSession] {
        lock.lock()
        defer { lock.unlock() }
        guard let db else { throw SQLiteDatabaseError.openFailed("Database closed") }
        let sql = "SELECT id, started_at, completed_at, duration_seconds, focus_patterns, estimated_calories, notes FROM workout_sessions ORDER BY started_at DESC;"
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else {
            throw SQLiteDatabaseError.prepareFailed(String(cString: sqlite3_errmsg(db)))
        }
        defer { sqlite3_finalize(stmt) }

        var sessions: [WorkoutSession] = []
        while sqlite3_step(stmt) == SQLITE_ROW {
            let id = String(cString: sqlite3_column_text(stmt, 0))
            let startedAt = Date(timeIntervalSince1970: sqlite3_column_double(stmt, 1))
            let completedAt = sqlite3_column_type(stmt, 2) == SQLITE_NULL ? nil : Date(timeIntervalSince1970: sqlite3_column_double(stmt, 2))
            let duration = Int(sqlite3_column_int(stmt, 3))
            let patternsStr = String(cString: sqlite3_column_text(stmt, 4))
            let calories = sqlite3_column_double(stmt, 5)
            let notes = String(cString: sqlite3_column_text(stmt, 6))
            let rawPatterns = (try? decoder.decode([String].self, from: Data(patternsStr.utf8))) ?? []
            let patterns = rawPatterns.compactMap { MovementPattern(rawValue: $0) }
            let sets = try fetchLoggedSetsUnlocked(sessionId: id, db: db)
            sessions.append(WorkoutSession(
                id: id,
                startedAt: startedAt,
                completedAt: completedAt,
                durationSeconds: duration,
                focusPatterns: patterns,
                estimatedCalories: calories,
                notes: notes,
                sets: sets
            ))
        }
        return sessions
    }

    private func fetchLoggedSetsUnlocked(sessionId: String, db: OpaquePointer) throws -> [LoggedSet] {
        let sql = "SELECT id, session_id, exercise_id, set_number, reps, weight_lbs, rpe, timestamp FROM logged_sets WHERE session_id = ? ORDER BY timestamp ASC;"
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else {
            throw SQLiteDatabaseError.prepareFailed(String(cString: sqlite3_errmsg(db)))
        }
        defer { sqlite3_finalize(stmt) }
        sqlite3_bind_text(stmt, 1, sessionId, -1, SQLITE_TRANSIENT)
        var sets: [LoggedSet] = []
        while sqlite3_step(stmt) == SQLITE_ROW {
            sets.append(LoggedSet(
                id: String(cString: sqlite3_column_text(stmt, 0)),
                sessionId: String(cString: sqlite3_column_text(stmt, 1)),
                exerciseId: String(cString: sqlite3_column_text(stmt, 2)),
                setNumber: Int(sqlite3_column_int(stmt, 3)),
                reps: Int(sqlite3_column_int(stmt, 4)),
                weightLbs: sqlite3_column_double(stmt, 5),
                rpe: Int(sqlite3_column_int(stmt, 6)),
                timestamp: Date(timeIntervalSince1970: sqlite3_column_double(stmt, 7))
            ))
        }
        return sets
    }

    func saveWorkoutSession(_ session: WorkoutSession) throws {
        lock.lock()
        defer { lock.unlock() }
        guard let db else { throw SQLiteDatabaseError.openFailed("Database closed") }
        try execute("BEGIN TRANSACTION;")
        do {
            let sql = """
            INSERT OR REPLACE INTO workout_sessions (id, started_at, completed_at, duration_seconds, focus_patterns, estimated_calories, notes)
            VALUES (?, ?, ?, ?, ?, ?, ?);
            """
            var stmt: OpaquePointer?
            guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else {
                throw SQLiteDatabaseError.prepareFailed(String(cString: sqlite3_errmsg(db)))
            }
            defer { sqlite3_finalize(stmt) }
            let patternsJSON = String(data: try encoder.encode(session.focusPatterns.map(\.rawValue)), encoding: .utf8) ?? "[]"
            sqlite3_bind_text(stmt, 1, session.id, -1, SQLITE_TRANSIENT)
            sqlite3_bind_double(stmt, 2, session.startedAt.timeIntervalSince1970)
            if let c = session.completedAt {
                sqlite3_bind_double(stmt, 3, c.timeIntervalSince1970)
            } else {
                sqlite3_bind_null(stmt, 3)
            }
            sqlite3_bind_int(stmt, 4, Int32(session.durationSeconds))
            sqlite3_bind_text(stmt, 5, patternsJSON, -1, SQLITE_TRANSIENT)
            sqlite3_bind_double(stmt, 6, session.estimatedCalories)
            sqlite3_bind_text(stmt, 7, session.notes, -1, SQLITE_TRANSIENT)
            guard sqlite3_step(stmt) == SQLITE_DONE else {
                throw SQLiteDatabaseError.stepFailed(String(cString: sqlite3_errmsg(db)))
            }

            let setSQL = """
            INSERT OR REPLACE INTO logged_sets (id, session_id, exercise_id, set_number, reps, weight_lbs, rpe, timestamp)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?);
            """
            var setStmt: OpaquePointer?
            guard sqlite3_prepare_v2(db, setSQL, -1, &setStmt, nil) == SQLITE_OK else {
                throw SQLiteDatabaseError.prepareFailed(String(cString: sqlite3_errmsg(db)))
            }
            defer { sqlite3_finalize(setStmt) }
            for set in session.sets {
                sqlite3_reset(setStmt)
                sqlite3_clear_bindings(setStmt)
                sqlite3_bind_text(setStmt, 1, set.id, -1, SQLITE_TRANSIENT)
                sqlite3_bind_text(setStmt, 2, session.id, -1, SQLITE_TRANSIENT)
                sqlite3_bind_text(setStmt, 3, set.exerciseId, -1, SQLITE_TRANSIENT)
                sqlite3_bind_int(setStmt, 4, Int32(set.setNumber))
                sqlite3_bind_int(setStmt, 5, Int32(set.reps))
                sqlite3_bind_double(setStmt, 6, set.weightLbs)
                sqlite3_bind_int(setStmt, 7, Int32(set.rpe))
                sqlite3_bind_double(setStmt, 8, set.timestamp.timeIntervalSince1970)
                guard sqlite3_step(setStmt) == SQLITE_DONE else {
                    throw SQLiteDatabaseError.stepFailed(String(cString: sqlite3_errmsg(db)))
                }
            }
            try execute("COMMIT;")
        } catch {
            try? execute("ROLLBACK;")
            throw error
        }
    }

    // MARK: - App Metadata

    func getMetadata(key: String) throws -> String? {
        lock.lock()
        defer { lock.unlock() }
        guard let db else { throw SQLiteDatabaseError.openFailed("Database closed") }
        let sql = "SELECT value FROM app_metadata WHERE key = ?;"
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else {
            throw SQLiteDatabaseError.prepareFailed(String(cString: sqlite3_errmsg(db)))
        }
        defer { sqlite3_finalize(stmt) }
        sqlite3_bind_text(stmt, 1, key, -1, SQLITE_TRANSIENT)
        if sqlite3_step(stmt) == SQLITE_ROW {
            return String(cString: sqlite3_column_text(stmt, 0))
        }
        return nil
    }

    func setMetadata(key: String, value: String) throws {
        lock.lock()
        defer { lock.unlock() }
        guard let db else { throw SQLiteDatabaseError.openFailed("Database closed") }
        let sql = "INSERT OR REPLACE INTO app_metadata (key, value) VALUES (?, ?);"
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else {
            throw SQLiteDatabaseError.prepareFailed(String(cString: sqlite3_errmsg(db)))
        }
        defer { sqlite3_finalize(stmt) }
        sqlite3_bind_text(stmt, 1, key, -1, SQLITE_TRANSIENT)
        sqlite3_bind_text(stmt, 2, value, -1, SQLITE_TRANSIENT)
        guard sqlite3_step(stmt) == SQLITE_DONE else {
            throw SQLiteDatabaseError.stepFailed(String(cString: sqlite3_errmsg(db)))
        }
    }

    var hasCompletedOnboarding: Bool {
        get { (try? getMetadata(key: "has_completed_onboarding")) == "true" }
        set { try? setMetadata(key: "has_completed_onboarding", value: newValue ? "true" : "false") }
    }

    // MARK: - Export & Import

    func exportSQLiteData() throws -> Data {
        lock.lock()
        if let db {
            sqlite3_wal_checkpoint_v2(db, nil, SQLITE_CHECKPOINT_FULL, nil, nil)
        }
        lock.unlock()
        return try Data(contentsOf: databaseURL)
    }

    func importSQLiteData(_ data: Data) throws {
        let magic = Data("SQLite format 3\0".utf8)
        guard data.count > 100, data.prefix(magic.count) == magic else {
            throw SQLiteDatabaseError.invalidBackupFile("Not a valid SQLite database file.")
        }
        close()
        try data.write(to: databaseURL, options: .atomic)
        try open()
        try createSchema()
    }

    func exportJSONSnapshot() throws -> Data {
        let snapshot = FullStateSnapshot(
            exportedAt: Date(),
            schemaVersion: 1,
            profiles: try fetchEquipmentProfiles(),
            goals: try fetchGoals(),
            nodeProgress: try fetchNodeProgress(),
            sessions: try fetchWorkoutSessions(),
            hasCompletedOnboarding: hasCompletedOnboarding
        )
        let jsonEncoder = JSONEncoder()
        jsonEncoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        jsonEncoder.dateEncodingStrategy = .iso8601
        return try jsonEncoder.encode(snapshot)
    }

    func importJSONSnapshot(_ data: Data) throws {
        let jsonDecoder = JSONDecoder()
        jsonDecoder.dateDecodingStrategy = .iso8601
        let snapshot = try jsonDecoder.decode(FullStateSnapshot.self, from: data)
        for profile in snapshot.profiles {
            try saveEquipmentProfile(profile)
        }
        for goal in snapshot.goals {
            try saveGoal(goal)
        }
        for progress in snapshot.nodeProgress {
            try saveNodeProgress(progress)
        }
        for session in snapshot.sessions {
            try saveWorkoutSession(session)
        }
        hasCompletedOnboarding = snapshot.hasCompletedOnboarding
    }

    func exportWorkoutCSV() throws -> Data {
        let sessions = try fetchWorkoutSessions()
        let exercises = Dictionary(uniqueKeysWithValues: try fetchExercises().map { ($0.id, $0.name) })
        let iso = ISO8601DateFormatter()
        var lines = ["session_id,started_at,duration_seconds,exercise_id,exercise_name,set_number,reps,weight_lbs,rpe,set_timestamp"]
        for session in sessions {
            for set in session.sets {
                let exName = (exercises[set.exerciseId] ?? set.exerciseId).replacingOccurrences(of: "\"", with: "\"\"")
                lines.append("\(session.id),\(iso.string(from: session.startedAt)),\(session.durationSeconds),\(set.exerciseId),\"\(exName)\",\(set.setNumber),\(set.reps),\(set.weightLbs),\(set.rpe),\(iso.string(from: set.timestamp))")
            }
        }
        return Data(lines.joined(separator: "\n").utf8)
    }
}
