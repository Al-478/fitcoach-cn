import Foundation
import HealthKit

final class HealthKitService: HealthKitServiceProtocol {
    private let store = HKHealthStore()

    func requestAuthorization() async throws -> HealthAuthorizationStatus {
        guard HKHealthStore.isHealthDataAvailable() else { return .denied }
        let quantityTypes = [
            HKObjectType.quantityType(forIdentifier: .stepCount),
            HKObjectType.quantityType(forIdentifier: .activeEnergyBurned),
            HKObjectType.quantityType(forIdentifier: .heartRate),
            HKObjectType.quantityType(forIdentifier: .bodyMass)
        ].compactMap { $0 }
        let readTypes = Set(quantityTypes.map { $0 as HKObjectType })
        let writeTypes: Set<HKSampleType> = [
            HKObjectType.workoutType()
        ]
        try await store.requestAuthorization(toShare: writeTypes, read: readTypes)
        return .authorized
    }

    func fetchTodaySummary() async throws -> HealthSummary {
        let start = Calendar.current.startOfDay(for: Date())
        async let steps = sumQuantity(.stepCount, unit: .count(), start: start)
        async let energy = sumQuantity(.activeEnergyBurned, unit: .kilocalorie(), start: start)
        async let heartRate = latestQuantity(.heartRate, unit: HKUnit.count().unitDivided(by: .minute()))
        async let bodyMass = latestQuantity(.bodyMass, unit: .gramUnit(with: .kilo))
        return HealthSummary(
            stepCount: Int(try await steps),
            activeEnergyKcal: try await energy,
            heartRate: try await heartRate,
            bodyMassKg: try await bodyMass,
            isAuthorized: true
        )
    }

    func fetchBodyMassHistory(days: Int) async throws -> [BodyMassSample] {
        guard let type = HKObjectType.quantityType(forIdentifier: .bodyMass) else { return [] }
        let start = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        let predicate = HKQuery.predicateForSamples(withStart: start, end: Date())
        return try await withCheckedThrowingContinuation { continuation in
            let query = HKSampleQuery(sampleType: type, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: nil) { _, samples, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                let values = (samples as? [HKQuantitySample] ?? []).map {
                    BodyMassSample(date: $0.startDate, kg: $0.quantity.doubleValue(for: .gramUnit(with: .kilo)))
                }
                continuation.resume(returning: values)
            }
            store.execute(query)
        }
    }

    func saveWorkout(_ session: WorkoutSessionEntity) async throws {
        let start = session.startedAt
        let end = session.endedAt ?? Date()
        let energy = HKQuantity(unit: .kilocalorie(), doubleValue: max(20, Double(session.durationSeconds) / 60 * 5))
        let workout = HKWorkout(
            activityType: .traditionalStrengthTraining,
            start: start,
            end: end,
            duration: TimeInterval(session.durationSeconds),
            totalEnergyBurned: energy,
            totalDistance: nil,
            metadata: ["source": "FitCoach CN"]
        )
        try await store.save(workout)
    }

    private func sumQuantity(_ identifier: HKQuantityTypeIdentifier, unit: HKUnit, start: Date) async throws -> Double {
        guard let type = HKObjectType.quantityType(forIdentifier: identifier) else { return 0 }
        let predicate = HKQuery.predicateForSamples(withStart: start, end: Date())
        return try await withCheckedThrowingContinuation { continuation in
            let query = HKStatisticsQuery(quantityType: type, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, statistics, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                continuation.resume(returning: statistics?.sumQuantity()?.doubleValue(for: unit) ?? 0)
            }
            store.execute(query)
        }
    }

    private func latestQuantity(_ identifier: HKQuantityTypeIdentifier, unit: HKUnit) async throws -> Double? {
        guard let type = HKObjectType.quantityType(forIdentifier: identifier) else { return nil }
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
        return try await withCheckedThrowingContinuation { continuation in
            let query = HKSampleQuery(sampleType: type, predicate: nil, limit: 1, sortDescriptors: [sort]) { _, samples, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                let sample = (samples as? [HKQuantitySample])?.first
                continuation.resume(returning: sample?.quantity.doubleValue(for: unit))
            }
            store.execute(query)
        }
    }
}
