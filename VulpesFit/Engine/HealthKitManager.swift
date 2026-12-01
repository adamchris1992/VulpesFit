import Foundation
import HealthKit

@MainActor
final class HealthKitManager {
    private let store: HKHealthStore? = {
        guard ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] == nil,
              HKHealthStore.isHealthDataAvailable() else {
            return nil
        }
        return HKHealthStore()
    }()

    private(set) var latestBodyWeightLbs: Double?

    func requestAuthorizationIfNeeded() async {
        guard let store else { return }
        let readTypes: Set<HKObjectType> = [
            HKQuantityType(.bodyMass)
        ]
        let shareTypes: Set<HKSampleType> = [
            HKWorkoutType.workoutType(),
            HKQuantityType(.activeEnergyBurned)
        ]
        do {
            try await store.requestAuthorization(toShare: shareTypes, read: readTypes)
            await fetchLatestBodyWeight()
        } catch {
            // HealthKit authorization denied or unavailable; continue 100% locally.
        }
    }

    func fetchLatestBodyWeight() async {
        guard let store else { return }
        let bodyMassType = HKQuantityType(.bodyMass)
        let descriptor = HKSampleQueryDescriptor(
            predicates: [.quantitySample(type: bodyMassType)],
            sortDescriptors: [SortDescriptor(\.endDate, order: .reverse)],
            limit: 1
        )
        do {
            let samples = try await descriptor.result(for: store)
            if let sample = samples.first {
                self.latestBodyWeightLbs = sample.quantity.doubleValue(for: .pound())
            }
        } catch {
            // Ignore if unavailable or unauthorized
        }
    }

    func logWorkout(_ session: WorkoutSession) async {
        guard let store, let endDate = session.completedAt else { return }
        await Self.saveWorkout(
            store: store,
            startedAt: session.startedAt,
            endDate: endDate,
            estimatedCalories: session.estimatedCalories
        )
    }

    private nonisolated static func saveWorkout(
        store: HKHealthStore,
        startedAt: Date,
        endDate: Date,
        estimatedCalories: Double
    ) async {
        let config = HKWorkoutConfiguration()
        config.activityType = .traditionalStrengthTraining
        config.locationType = .indoor

        let builder = HKWorkoutBuilder(healthStore: store, configuration: config, device: .local())
        do {
            try await builder.beginCollection(at: startedAt)
            let energy = HKQuantity(unit: .kilocalorie(), doubleValue: max(10, estimatedCalories))
            let energySample = HKCumulativeQuantitySample(
                type: HKQuantityType(.activeEnergyBurned),
                quantity: energy,
                start: startedAt,
                end: endDate
            )
            try await builder.addSamples([energySample])
            try await builder.endCollection(at: endDate)
            _ = try await builder.finishWorkout()
        } catch {
            // Ignore if HealthKit write permission wasn't granted
        }
    }
}
