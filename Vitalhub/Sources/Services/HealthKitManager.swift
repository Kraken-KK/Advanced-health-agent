import Foundation
import HealthKit
import Combine

class HealthKitManager: ObservableObject {
    static let shared = HealthKitManager()

    let healthStore = HKHealthStore()

    @Published var isAuthorized: Bool = false
    @Published var stepCount: Int = 0
    @Published var heartRate: Double = 0.0
    @Published var activeEnergy: Double = 0.0
    @Published var sleepDuration: Double = 0.0

    // Types we want to read
    private let readTypes: Set<HKObjectType> = [
        HKObjectType.quantityType(forIdentifier: .stepCount)!,
        HKObjectType.quantityType(forIdentifier: .heartRate)!,
        HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!,
        HKObjectType.quantityType(forIdentifier: .dietaryEnergyConsumed)!,
        HKObjectType.quantityType(forIdentifier: .height)!,
        HKObjectType.quantityType(forIdentifier: .bodyMass)!,
        HKObjectType.quantityType(forIdentifier: .bloodPressureSystolic)!,
        HKObjectType.quantityType(forIdentifier: .bloodPressureDiastolic)!,
        HKObjectType.quantityType(forIdentifier: .bloodGlucose)!,
        HKObjectType.quantityType(forIdentifier: .bodyTemperature)!,
        HKObjectType.categoryType(forIdentifier: .sleepAnalysis)!,
        HKObjectType.characteristicType(forIdentifier: .dateOfBirth)!,
        HKObjectType.characteristicType(forIdentifier: .biologicalSex)!
    ]

    // Types we want to write
    private let writeTypes: Set<HKSampleType> = [
        HKObjectType.quantityType(forIdentifier: .dietaryEnergyConsumed)!,
        HKObjectType.quantityType(forIdentifier: .bodyMass)!,
        HKObjectType.quantityType(forIdentifier: .bloodPressureSystolic)!,
        HKObjectType.quantityType(forIdentifier: .bloodPressureDiastolic)!,
        HKObjectType.quantityType(forIdentifier: .bloodGlucose)!,
        HKObjectType.quantityType(forIdentifier: .bodyTemperature)!,
        HKObjectType.categoryType(forIdentifier: .sleepAnalysis)!
    ]

    private init() {
        requestAuthorization()
    }

    func requestAuthorization() {
        guard HKHealthStore.isHealthDataAvailable() else {
            print("HealthKit is not available on this device.")
            return
        }

        healthStore.requestAuthorization(toShare: writeTypes, read: readTypes) { [weak self] success, error in
            DispatchQueue.main.async {
                self?.isAuthorized = success
                if success {
                    self?.fetchHealthData()
                } else if let error = error {
                    print("HealthKit authorization failed: \(error.localizedDescription)")
                }
            }
        }
    }

    func fetchHealthData() {
        fetchStepCount()
        fetchLatestHeartRate()
        fetchActiveEnergyBurned()
        fetchSleepAnalysis()
    }

    private func fetchStepCount() {
        guard let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount) else { return }

        let now = Date()
        let startOfDay = Calendar.current.startOfDay(for: now)
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: now, options: .strictStartDate)

        let query = HKStatisticsQuery(quantityType: stepType, quantitySamplePredicate: predicate, options: .cumulativeSum) { [weak self] _, result, error in
            guard let result = result, let sum = result.sumQuantity() else {
                print("Failed to fetch steps: \(error?.localizedDescription ?? "Unknown error")")
                return
            }

            DispatchQueue.main.async {
                self?.stepCount = Int(sum.doubleValue(for: HKUnit.count()))
            }
        }

        healthStore.execute(query)
    }

    private func fetchLatestHeartRate() {
        guard let heartRateType = HKQuantityType.quantityType(forIdentifier: .heartRate) else { return }

        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        let query = HKSampleQuery(sampleType: heartRateType, predicate: nil, limit: 1, sortDescriptors: [sortDescriptor]) { [weak self] _, samples, error in
            guard let sample = samples?.first as? HKQuantitySample else {
                return
            }

            DispatchQueue.main.async {
                self?.heartRate = sample.quantity.doubleValue(for: HKUnit(from: "count/min"))
            }
        }

        healthStore.execute(query)
    }

    private func fetchActiveEnergyBurned() {
        guard let energyType = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned) else { return }

        let now = Date()
        let startOfDay = Calendar.current.startOfDay(for: now)
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: now, options: .strictStartDate)

        let query = HKStatisticsQuery(quantityType: energyType, quantitySamplePredicate: predicate, options: .cumulativeSum) { [weak self] _, result, error in
            guard let result = result, let sum = result.sumQuantity() else {
                return
            }

            DispatchQueue.main.async {
                self?.activeEnergy = sum.doubleValue(for: HKUnit.kilocalorie())
            }
        }

        healthStore.execute(query)
    }

    // Add method to save dietary energy (calories)
    func saveDietaryEnergy(calories: Double, date: Date = Date(), completion: @escaping (Bool, Error?) -> Void) {
        guard let type = HKQuantityType.quantityType(forIdentifier: .dietaryEnergyConsumed) else { return }

        let quantity = HKQuantity(unit: .kilocalorie(), doubleValue: calories)
        let sample = HKQuantitySample(type: type, quantity: quantity, start: date, end: date)

        healthStore.save(sample) { success, error in
            DispatchQueue.main.async {
                completion(success, error)
            }
        }
    }

    // Save Blood Pressure
    func saveBloodPressure(systolic: Double, diastolic: Double, date: Date = Date(), completion: @escaping (Bool, Error?) -> Void) {
        guard let systolicType = HKQuantityType.quantityType(forIdentifier: .bloodPressureSystolic),
              let diastolicType = HKQuantityType.quantityType(forIdentifier: .bloodPressureDiastolic),
              let correlationType = HKCorrelationType.correlationType(forIdentifier: .bloodPressure) else {
            return
        }

        let systolicSample = HKQuantitySample(type: systolicType, quantity: HKQuantity(unit: .millimeterOfMercury(), doubleValue: systolic), start: date, end: date)
        let diastolicSample = HKQuantitySample(type: diastolicType, quantity: HKQuantity(unit: .millimeterOfMercury(), doubleValue: diastolic), start: date, end: date)

        let correlation = HKCorrelation(type: correlationType, start: date, end: date, objects: [systolicSample, diastolicSample])

        healthStore.save(correlation) { success, error in
            DispatchQueue.main.async {
                completion(success, error)
            }
        }
    }

    // Save Blood Glucose
    func saveBloodGlucose(value: Double, date: Date = Date(), completion: @escaping (Bool, Error?) -> Void) {
        guard let type = HKQuantityType.quantityType(forIdentifier: .bloodGlucose) else { return }

        // Assuming unit is mg/dL
        let unit = HKUnit(from: "mg/dL")
        let quantity = HKQuantity(unit: unit, doubleValue: value)
        let sample = HKQuantitySample(type: type, quantity: quantity, start: date, end: date)

        healthStore.save(sample) { success, error in
            DispatchQueue.main.async {
                completion(success, error)
            }
        }
    }

    // Save Body Temperature
    func saveBodyTemperature(value: Double, date: Date = Date(), completion: @escaping (Bool, Error?) -> Void) {
        guard let type = HKQuantityType.quantityType(forIdentifier: .bodyTemperature) else { return }

        let unit = HKUnit.degreeCelsius()
        let quantity = HKQuantity(unit: unit, doubleValue: value)
        let sample = HKQuantitySample(type: type, quantity: quantity, start: date, end: date)

        healthStore.save(sample) { success, error in
            DispatchQueue.main.async {
                completion(success, error)
            }
        }
    }

    private func fetchSleepAnalysis() {
        guard let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) else { return }

        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
        // Fetch the last 7 days to find the most recent sleep
        let startDate = Calendar.current.date(byAdding: .day, value: -7, to: Date())
        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: Date(), options: .strictStartDate)

        let query = HKSampleQuery(sampleType: sleepType, predicate: predicate, limit: 30, sortDescriptors: [sortDescriptor]) { [weak self] _, samples, error in
            guard let samples = samples as? [HKCategorySample] else {
                return
            }

            // Calculate total sleep duration for the most recent night
            // Grouping by day or just summing the latest contiguous block.
            // For simplicity, we just take the sum of inBed or asleep states from the last 24 hours.
            let last24Hours = Date().addingTimeInterval(-86400)
            let recentSamples = samples.filter { $0.startDate >= last24Hours }

            let totalSleepSeconds = recentSamples.reduce(0.0) { total, sample in
                // Only count actual sleep states to avoid double-counting "inBed" overlapping with "asleep"
                let isAsleep = sample.value == HKCategoryValueSleepAnalysis.asleep.rawValue ||
                               sample.value == HKCategoryValueSleepAnalysis.asleepCore.rawValue ||
                               sample.value == HKCategoryValueSleepAnalysis.asleepDeep.rawValue ||
                               sample.value == HKCategoryValueSleepAnalysis.asleepREM.rawValue ||
                               sample.value == HKCategoryValueSleepAnalysis.asleepUnspecified.rawValue

                if isAsleep {
                    return total + sample.endDate.timeIntervalSince(sample.startDate)
                }
                return total
            }

            DispatchQueue.main.async {
                self?.sleepDuration = totalSleepSeconds / 3600.0 // Convert to hours
            }
        }

        healthStore.execute(query)
    }

    func saveSleepAnalysis(startDate: Date, endDate: Date, completion: @escaping (Bool, Error?) -> Void) {
        guard let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) else { return }

        // For writing, we typically use .asleepUnspecified or similar. We'll use asleepUnspecified
        let sample = HKCategorySample(type: sleepType, value: HKCategoryValueSleepAnalysis.asleepUnspecified.rawValue, start: startDate, end: endDate)

        healthStore.save(sample) { success, error in
            DispatchQueue.main.async {
                self.fetchSleepAnalysis()
                completion(success, error)
            }
        }
    }
}
