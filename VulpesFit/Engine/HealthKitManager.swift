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
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
        let query = HKSampleQuery(sampleType: bodyMassType, predicate: nil, limit: 1, sortDescriptors: [sort]) { _, samples, _ in
            guard let sample = samples?.first as? HKQuantitySample else { return }
            let lbs = sample.quantity.doubleValue(for: .pound())
            Task { @MainActor in
                self.latestBodyWeightLbs = lbs
            }
        }
        store.execute(query)
    }

    func logWorkout(_ session: WorkoutSession) async {
        guard let store, let endDate = session.completedAt else { return }
        let config = HKWorkoutConfiguration()
        config.activityType = .traditionalStrengthTraining
        config.locationType = .indoor

        let builder = HKWorkoutBuilder(healthStore: store, configuration: config, device: .local())
        do {
            try await builder.beginCollection(at: session.startedAt)
            let energy = HKQuantity(unit: .kilocalorie(), doubleValue: max(10, session.estimatedCalories))
            let energySample = HKCumulativeQuantitySample(
                type: HKQuantityType(.activeEnergyBurned),
                quantity: energy,
                start: session.startedAt,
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
