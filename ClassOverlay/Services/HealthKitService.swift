import Foundation
import HealthKit

@MainActor
final class HealthKitService: ObservableObject {
    @Published var workouts: [WorkoutRecord] = []
    @Published var isLoading = false
    @Published var hasRequestedAuthorization = false
    @Published var errorMessage: String?
    @Published var isShowingSampleData = false

    private let store = HKHealthStore()

    var isHealthDataAvailable: Bool {
        HKHealthStore.isHealthDataAvailable()
    }

    private var readTypes: Set<HKObjectType> {
        var types: Set<HKObjectType> = [HKObjectType.workoutType()]
        if let hr = HKObjectType.quantityType(forIdentifier: .heartRate) {
            types.insert(hr)
        }
        if let energy = HKObjectType.quantityType(forIdentifier: .activeEnergyBurned) {
            types.insert(energy)
        }
        return types
    }

    func requestAuthorizationAndLoad() async {
        guard isHealthDataAvailable else {
            errorMessage = "Apple Health is not available on this device."
            return
        }

        isLoading = true
        errorMessage = nil

        do {
            try await store.requestAuthorization(toShare: [], read: readTypes)
            hasRequestedAuthorization = true
            await fetchRecentWorkouts()
        } catch {
            errorMessage = "Could not connect to Apple Health: \(error.localizedDescription)"
            isLoading = false
        }
    }

    func fetchRecentWorkouts(limit: Int = 50) async {
        guard isHealthDataAvailable else {
            isLoading = false
            return
        }

        isLoading = true
        errorMessage = nil

        do {
            let hkWorkouts = try await queryWorkouts(limit: limit)
            var records: [WorkoutRecord] = []
            records.reserveCapacity(hkWorkouts.count)

            for workout in hkWorkouts {
                let avgHR = await fetchAverageHeartRate(for: workout)
                let maxHR = await fetchMaxHeartRate(for: workout)
                let calories = await fetchActiveCalories(for: workout)
                records.append(
                    WorkoutRecord(
                        id: workout.uuid,
                        startDate: workout.startDate,
                        endDate: workout.endDate,
                        durationSeconds: workout.duration,
                        averageHeartRateBPM: avgHR,
                        maxHeartRateBPM: maxHR,
                        activeCaloriesKcal: calories,
                        activityType: workout.workoutActivityType,
                        sourceName: workout.sourceRevision.source.name,
                        isSample: false
                    )
                )
            }

            workouts = records
            isShowingSampleData = false
        } catch {
            errorMessage = "Unable to load workouts: \(error.localizedDescription)"
        }

        isLoading = false
    }

    func loadSampleWorkouts() {
        errorMessage = nil
        workouts = WorkoutRecord.sampleWorkouts()
        isShowingSampleData = true
    }

    private func queryWorkouts(limit: Int) async throws -> [HKWorkout] {
        try await withCheckedThrowingContinuation { continuation in
            let sort = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
            let query = HKSampleQuery(
                sampleType: .workoutType(),
                predicate: nil,
                limit: limit,
                sortDescriptors: [sort]
            ) { _, samples, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                continuation.resume(returning: (samples as? [HKWorkout]) ?? [])
            }
            store.execute(query)
        }
    }

    private func fetchAverageHeartRate(for workout: HKWorkout) async -> Double? {
        guard let hrType = HKQuantityType.quantityType(forIdentifier: .heartRate) else {
            return nil
        }
        let unit = HKUnit.count().unitDivided(by: .minute())

        if let stats = workout.statistics(for: hrType),
           let avg = stats.averageQuantity() {
            return avg.doubleValue(for: unit)
        }

        return await fetchStatistic(
            quantityType: hrType,
            unit: unit,
            options: .discreteAverage,
            start: workout.startDate,
            end: workout.endDate
        )
    }

    private func fetchMaxHeartRate(for workout: HKWorkout) async -> Double? {
        guard let hrType = HKQuantityType.quantityType(forIdentifier: .heartRate) else {
            return nil
        }
        let unit = HKUnit.count().unitDivided(by: .minute())

        if let stats = workout.statistics(for: hrType),
           let maxVal = stats.maximumQuantity() {
            return maxVal.doubleValue(for: unit)
        }

        return await fetchStatistic(
            quantityType: hrType,
            unit: unit,
            options: .discreteMax,
            start: workout.startDate,
            end: workout.endDate
        )
    }

    private func fetchActiveCalories(for workout: HKWorkout) async -> Double? {
        guard let energyType = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned) else {
            return nil
        }
        let unit = HKUnit.kilocalorie()

        if let stats = workout.statistics(for: energyType),
           let sum = stats.sumQuantity() {
            return sum.doubleValue(for: unit)
        }

        return await fetchStatistic(
            quantityType: energyType,
            unit: unit,
            options: .cumulativeSum,
            start: workout.startDate,
            end: workout.endDate
        )
    }

    private func fetchStatistic(
        quantityType: HKQuantityType,
        unit: HKUnit,
        options: HKStatisticsOptions,
        start: Date,
        end: Date
    ) async -> Double? {
        await withCheckedContinuation { continuation in
            let predicate = HKQuery.predicateForSamples(withStart: start, end: end, options: .strictStartDate)
            let query = HKStatisticsQuery(
                quantityType: quantityType,
                quantitySamplePredicate: predicate,
                options: options
            ) { _, result, _ in
                guard let result else {
                    continuation.resume(returning: nil)
                    return
                }
                let quantity: HKQuantity?
                if options.contains(.discreteAverage) {
                    quantity = result.averageQuantity()
                } else if options.contains(.discreteMax) {
                    quantity = result.maximumQuantity()
                } else {
                    quantity = result.sumQuantity()
                }
                continuation.resume(returning: quantity?.doubleValue(for: unit))
            }
            store.execute(query)
        }
    }
}
