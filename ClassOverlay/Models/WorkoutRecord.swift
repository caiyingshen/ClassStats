import Foundation
import HealthKit

struct WorkoutRecord: Identifiable, Hashable {
    let id: UUID
    let startDate: Date
    let endDate: Date
    let durationSeconds: TimeInterval
    let averageHeartRateBPM: Double?
    let maxHeartRateBPM: Double?
    let activeCaloriesKcal: Double?
    let activityType: HKWorkoutActivityType
    let sourceName: String
    let isSample: Bool

    var activityDisplayName: String {
        switch activityType {
        case .pilates: return "Pilates"
        case .coreTraining: return "Core Training"
        case .functionalStrengthTraining: return "Functional Strength"
        case .traditionalStrengthTraining: return "Strength Training"
        case .highIntensityIntervalTraining: return "HIIT"
        case .cycling: return "Indoor Cycle"
        case .yoga: return "Yoga"
        case .barre: return "Barre"
        case .boxing: return "Boxing"
        case .kickboxing: return "Kickboxing"
        case .crossTraining: return "Cross Training"
        case .flexibility: return "Flexibility"
        case .mindAndBody: return "Mind & Body"
        case .running: return "Running"
        case .rowing: return "Rowing"
        case .mixedCardio: return "Mixed Cardio"
        default: return "Workout"
        }
    }

    var activitySymbol: String {
        switch activityType {
        case .pilates: return "figure.pilates"
        case .coreTraining: return "figure.core.training"
        case .functionalStrengthTraining, .traditionalStrengthTraining: return "dumbbell.fill"
        case .highIntensityIntervalTraining, .crossTraining, .mixedCardio: return "flame.fill"
        case .cycling: return "figure.indoor.cycle"
        case .yoga, .mindAndBody, .flexibility: return "figure.yoga"
        case .barre: return "figure.barre"
        case .boxing, .kickboxing: return "figure.boxing"
        case .running: return "figure.run"
        case .rowing: return "figure.rower"
        default: return "figure.mixed.cardio"
        }
    }

    var suggestedStudio: StudioType {
        switch activityType {
        case .pilates, .coreTraining:
            return .solidcore
        case .running:
            return .barrys
        case .cycling:
            return .handleBar
        case .yoga, .mindAndBody, .flexibility:
            return .yogaSix
        case .traditionalStrengthTraining, .functionalStrengthTraining:
            return .strength
        default:
            return .lifeTime
        }
    }

    var formattedDurationMinutes: Int {
        max(1, Int(round(durationSeconds / 60)))
    }

    var formattedAverageHeartRate: String {
        guard let hr = averageHeartRateBPM else { return "--" }
        return "\(Int(round(hr)))"
    }

    var formattedMaxHeartRate: String {
        guard let hr = maxHeartRateBPM else { return "--" }
        return "\(Int(round(hr)))"
    }

    var formattedCalories: String {
        guard let kcal = activeCaloriesKcal else { return "--" }
        return "\(Int(round(kcal)))"
    }

    static func sampleWorkouts(referenceDate: Date = .now) -> [WorkoutRecord] {
        let calendar = Calendar.current

        func makeDate(daysAgo: Int, hour: Int, minute: Int) -> Date {
            let day = calendar.date(byAdding: .day, value: -daysAgo, to: referenceDate) ?? referenceDate
            return calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day) ?? day
        }

        let sc1Start = makeDate(daysAgo: 0, hour: 7, minute: 30)
        let strengthStart = makeDate(daysAgo: 0, hour: 17, minute: 15)
        let lt1Start = makeDate(daysAgo: 1, hour: 17, minute: 45)
        let barrysStart = makeDate(daysAgo: 2, hour: 6, minute: 15)
        let hbStart = makeDate(daysAgo: 3, hour: 12, minute: 0)
        let y6Start = makeDate(daysAgo: 4, hour: 18, minute: 30)

        return [
            WorkoutRecord(
                id: UUID(),
                startDate: sc1Start,
                endDate: sc1Start.addingTimeInterval(50 * 60),
                durationSeconds: 50 * 60,
                averageHeartRateBPM: 138,
                maxHeartRateBPM: 168,
                activeCaloriesKcal: 268,
                activityType: .pilates,
                sourceName: "Apple Watch (Sample)",
                isSample: true
            ),
            WorkoutRecord(
                id: UUID(),
                startDate: strengthStart,
                endDate: strengthStart.addingTimeInterval(52 * 60),
                durationSeconds: 52 * 60,
                averageHeartRateBPM: 128,
                maxHeartRateBPM: 164,
                activeCaloriesKcal: 342,
                activityType: .traditionalStrengthTraining,
                sourceName: "Apple Watch (Sample)",
                isSample: true
            ),
            WorkoutRecord(
                id: UUID(),
                startDate: lt1Start,
                endDate: lt1Start.addingTimeInterval(60 * 60),
                durationSeconds: 60 * 60,
                averageHeartRateBPM: 156,
                maxHeartRateBPM: 182,
                activeCaloriesKcal: 514,
                activityType: .highIntensityIntervalTraining,
                sourceName: "Apple Watch (Sample)",
                isSample: true
            ),
            WorkoutRecord(
                id: UUID(),
                startDate: barrysStart,
                endDate: barrysStart.addingTimeInterval(50 * 60),
                durationSeconds: 50 * 60,
                averageHeartRateBPM: 162,
                maxHeartRateBPM: 188,
                activeCaloriesKcal: 548,
                activityType: .running,
                sourceName: "Apple Watch (Sample)",
                isSample: true
            ),
            WorkoutRecord(
                id: UUID(),
                startDate: hbStart,
                endDate: hbStart.addingTimeInterval(45 * 60),
                durationSeconds: 45 * 60,
                averageHeartRateBPM: 151,
                maxHeartRateBPM: 179,
                activeCaloriesKcal: 438,
                activityType: .cycling,
                sourceName: "Apple Watch (Sample)",
                isSample: true
            ),
            WorkoutRecord(
                id: UUID(),
                startDate: y6Start,
                endDate: y6Start.addingTimeInterval(60 * 60),
                durationSeconds: 60 * 60,
                averageHeartRateBPM: 118,
                maxHeartRateBPM: 141,
                activeCaloriesKcal: 245,
                activityType: .yoga,
                sourceName: "Apple Watch (Sample)",
                isSample: true
            )
        ]
    }

    static func manualBlank() -> WorkoutRecord {
        let now = Date.now
        let start = now.addingTimeInterval(-50 * 60)
        return WorkoutRecord(
            id: UUID(),
            startDate: start,
            endDate: now,
            durationSeconds: 50 * 60,
            averageHeartRateBPM: 135,
            maxHeartRateBPM: 165,
            activeCaloriesKcal: 260,
            activityType: .pilates,
            sourceName: "Manual Entry",
            isSample: false
        )
    }
}
