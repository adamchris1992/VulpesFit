import Charts
import SwiftUI
import UniformTypeIdentifiers

struct HistoryAndDataView: View {
    @Environment(AppStore.self) private var store

    @State private var exportURL: URL?
    @State private var importMode: ImportMode?
    @State private var dataAlertMessage: String?

    enum ImportMode: Identifiable {
        case sqlite, json
        var id: Self { self }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    summaryMetricsRow
                    weeklyMuscleSetsChart
                    workoutHistorySection
                    dataPortabilitySection
                }
                .padding(16)
            }
            .background(VulpesTheme.background)
            .navigationTitle("History & Data")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: Binding(
                get: { exportURL.map { ExportItem(url: $0) } },
                set: { if $0 == nil { exportURL = nil } }
            )) { item in
                DocumentExportPicker(fileURL: item.url) {
                    exportURL = nil
                }
            }
            .sheet(item: $importMode) { mode in
                DocumentImportPicker(
                    contentTypes: mode == .json ? [.json] : [.data, .database]
                ) { url in
                    handleImport(url: url, mode: mode)
                }
            }
            .alert("Local Data", isPresented: Binding(
                get: { dataAlertMessage != nil },
                set: { if !$0 { dataAlertMessage = nil } }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(dataAlertMessage ?? "")
            }
        }
    }

    private var summaryMetricsRow: some View {
        let unlockedCount = store.nodeProgress.values.filter(\.isUnlocked).count
        let masteredCount = store.nodeProgress.values.filter(\.isMastered).count
        let streak = computeStreakDays()

        return HStack(spacing: 10) {
            metricCard(title: "Workouts", value: "\(store.sessions.count)", color: VulpesTheme.emerald)
            metricCard(title: "Streak", value: "\(streak)d", color: VulpesTheme.amber)
            metricCard(title: "Nodes", value: "\(unlockedCount) (\(masteredCount)★)", color: VulpesTheme.textPrimary)
        }
    }

    private func metricCard(title: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(VulpesTheme.textSecondary)
            Text(value)
                .font(.title3.weight(.bold).monospacedDigit())
                .foregroundStyle(color)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .vulpesCard()
    }

    private var weeklyMuscleSetsChart: some View {
        let data = weeklyMuscleVolume()
        return VStack(alignment: .leading, spacing: 10) {
            Text("Weekly Sets per Muscle Group")
                .font(.headline)
                .foregroundStyle(VulpesTheme.textPrimary)

            if data.isEmpty {
                Text("Complete a workout to see your local muscle volume chart.")
                    .font(.subheadline)
                    .foregroundStyle(VulpesTheme.textSecondary)
                    .padding(.vertical, 24)
            } else {
                Chart(data, id: \.muscle) { item in
                    BarMark(
                        x: .value("Sets", item.sets),
                        y: .value("Muscle", item.muscle.displayName)
                    )
                    .foregroundStyle(VulpesTheme.emerald)
                    .cornerRadius(4)
                }
                .chartXAxis {
                    AxisMarks(values: .automatic(desiredCount: 4)) { _ in
                        AxisGridLine().foregroundStyle(VulpesTheme.border)
                        AxisValueLabel().foregroundStyle(VulpesTheme.textSecondary)
                    }
                }
                .chartYAxis {
                    AxisMarks { _ in
                        AxisValueLabel().foregroundStyle(VulpesTheme.textPrimary)
                    }
                }
                .frame(height: 220)
            }
        }
        .padding(16)
        .vulpesCard()
    }

    private var workoutHistorySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Recent Workouts")
                .font(.headline)
                .foregroundStyle(VulpesTheme.textPrimary)

            if store.sessions.isEmpty {
                Text("No workouts logged yet.")
                    .font(.subheadline)
                    .foregroundStyle(VulpesTheme.textSecondary)
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .vulpesCard()
            } else {
                ForEach(store.sessions.prefix(15)) { session in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(session.notes.isEmpty ? "Calisthenics Session" : session.notes)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(VulpesTheme.textPrimary)
                            Text(session.startedAt.formatted(date: .abbreviated, time: .shortened))
                                .font(.caption)
                                .foregroundStyle(VulpesTheme.textSecondary)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("\(session.sets.count) sets")
                                .font(.subheadline.weight(.bold).monospacedDigit())
                                .foregroundStyle(VulpesTheme.emerald)
                            Text("\(max(1, session.durationSeconds / 60)) min")
                                .font(.caption2.monospacedDigit())
                                .foregroundStyle(VulpesTheme.textSecondary)
                        }
                    }
                    .padding(14)
                    .vulpesCard()
                }
            }
        }
    }

    private var dataPortabilitySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("100% Local Data & Backups", systemImage: "externaldrive.fill")
                .font(.headline)
                .foregroundStyle(VulpesTheme.textPrimary)

            Text("Export or restore your local SQLite database, full JSON snapshot, or CSV workout logs via the iOS Files app.")
                .font(.caption)
                .foregroundStyle(VulpesTheme.textSecondary)

            HStack(spacing: 10) {
                exportButton(title: "Export .sqlite") { exportSQLite() }
                exportButton(title: "Export .json") { exportJSON() }
                exportButton(title: "Export .csv") { exportCSV() }
            }

            HStack(spacing: 10) {
                Button {
                    importMode = .sqlite
                } label: {
                    Text("Import .sqlite")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(VulpesTheme.amber)
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .vulpesCard(border: VulpesTheme.amber.opacity(0.6))
                }

                Button {
                    importMode = .json
                } label: {
                    Text("Import .json")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(VulpesTheme.amber)
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .vulpesCard(border: VulpesTheme.amber.opacity(0.6))
                }
            }
        }
        .padding(16)
        .vulpesCard()
    }

    private func exportButton(title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.caption.weight(.bold))
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .background(VulpesTheme.emerald)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
    }

    private func exportSQLite() {
        do {
            let data = try store.database.exportSQLiteData()
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("vulpesfit-backup.sqlite")
            try data.write(to: url, options: .atomic)
            exportURL = url
        } catch {
            dataAlertMessage = error.localizedDescription
        }
    }

    private func exportJSON() {
        do {
            let data = try store.database.exportJSONSnapshot()
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("vulpesfit-snapshot.json")
            try data.write(to: url, options: .atomic)
            exportURL = url
        } catch {
            dataAlertMessage = error.localizedDescription
        }
    }

    private func exportCSV() {
        do {
            let data = try store.database.exportWorkoutCSV()
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("vulpesfit-workouts.csv")
            try data.write(to: url, options: .atomic)
            exportURL = url
        } catch {
            dataAlertMessage = error.localizedDescription
        }
    }

    private func handleImport(url: URL, mode: ImportMode) {
        do {
            let data = try Data(contentsOf: url)
            switch mode {
            case .sqlite:
                try store.database.importSQLiteData(data)
            case .json:
                try store.database.importJSONSnapshot(data)
            }
            store.reloadAll()
            dataAlertMessage = "Backup restored successfully."
        } catch {
            dataAlertMessage = "Import failed: \(error.localizedDescription)"
        }
    }

    private func weeklyMuscleVolume() -> [(muscle: MuscleGroup, sets: Double)] {
        let exMap = Dictionary(uniqueKeysWithValues: store.exercises.map { ($0.id, $0) })
        let weekAgo = Date().addingTimeInterval(-7 * 24 * 3600)
        var counts: [MuscleGroup: Double] = [:]
        for session in store.sessions {
            for set in session.sets where set.timestamp >= weekAgo {
                guard let ex = exMap[set.exerciseId], !ex.isMobilityDrill else { continue }
                for (muscle, weight) in ex.primaryMuscles {
                    counts[muscle, default: 0] += weight
                }
            }
        }
        return counts.map { ($0.key, $0.value) }.sorted { $0.sets > $1.sets }
    }

    private func computeStreakDays() -> Int {
        let cal = Calendar.current
        let uniqueDays = Set(store.sessions.map { cal.startOfDay(for: $0.startedAt) })
        var streak = 0
        var cursor = cal.startOfDay(for: Date())
        while uniqueDays.contains(cursor) {
            streak += 1
            guard let prev = cal.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = prev
        }
        return streak
    }
}

private struct ExportItem: Identifiable {
    let id = UUID()
    let url: URL
}
