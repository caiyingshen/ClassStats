import Foundation
import SwiftUI

enum StudioType: String, CaseIterable, Identifiable, Codable {
    case solidcore
    case lifeTime
    case barrys
    case handleBar
    case yogaSix
    case strength

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .solidcore: return "[solidcore]"
        case .lifeTime: return "Life Time"
        case .barrys: return "Barry's"
        case .handleBar: return "Handle Bar"
        case .yogaSix: return "YogaSix"
        case .strength: return "Strength"
        }
    }

    var wordmark: String {
        switch self {
        case .solidcore: return "[solidcore]"
        case .lifeTime: return "LIFE TIME"
        case .barrys: return "BARRY'S"
        case .handleBar: return "THE HANDLE BAR"
        case .yogaSix: return "YOGASIX"
        case .strength: return "STRENGTH"
        }
    }

    var includesMuscleFocus: Bool {
        switch self {
        case .solidcore, .barrys:
            return true
        case .lifeTime, .handleBar, .yogaSix, .strength:
            return false
        }
    }

    var isStrengthMode: Bool {
        self == .strength
    }

    var formatFieldLabel: String {
        isStrengthMode ? "Workout Split" : "Class Format"
    }

    var defaultMuscleFocus: String {
        switch self {
        case .solidcore: return "Center Glutes + Back"
        case .barrys: return "Arms & Abs"
        default: return ""
        }
    }

    var accentColor: Color {
        switch self {
        case .solidcore: return .solidcoreBlue
        case .lifeTime: return .lifeTimeGold
        case .barrys: return .barrysRed
        case .handleBar: return .handleBarTeal
        case .yogaSix: return .yogaSixSage
        case .strength: return .strengthViolet
        }
    }

    var presetFormats: [String] {
        switch self {
        case .solidcore:
            return [
                "Signature50",
                "Starter50",
                "Foundation50",
                "Focus50: Core + Obliques + Upper Body",
                "Focus50: Core + Obliques + Lower Body",
                "Focus50: Core + Lower + Upper Body",
                "Power30: Core + Lower Body",
                "Power30: Core + Upper Body",
                "Power30: Core + Obliques",
                "Advanced50",
                "Advanced65"
            ]
        case .lifeTime:
            return [
                "GTX",
                "Alpha Strength",
                "Alpha Conditioning",
                "Ultra Fit",
                "Barbell Shred",
                "Metro Shred",
                "Strike",
                "AMP Cycle",
                "PWR Cycle",
                "EDG Cycle",
                "SOL Yoga",
                "Flow Yoga",
                "Root Yoga",
                "Surrender Yoga",
                "Barre",
                "Core Pilates",
                "Reformer Pilates",
                "Warrior Sculpt",
                "Gluteus Maxout",
                "Chisel"
            ]
        case .barrys:
            return [
                "Run x Lift",
                "LIFT (Double Floor)",
                "Run x Lift (50 min)",
                "Run x Lift (60 min)",
                "LIFT (50 min)",
                "LIFT (60 min)",
                "Arms & Abs",
                "Chest, Back & Abs",
                "Abs & Ass",
                "Full Body (Lower Focus)",
                "Full Body (Upper Focus)",
                "Total Body"
            ]
        case .handleBar:
            return [
                "CYCLE (45 min)",
                "CYCLE (60 min)",
                "SCULPT",
                "SCULPT (Heated)",
                "PILATES FUSION",
                "STRENGTH",
                "FLOW",
                "Cycle & Strength",
                "Strength & Sculpt",
                "HB Heat"
            ]
        case .yogaSix:
            return [
                "Y6 101",
                "Y6 Restore",
                "Y6 Slow Flow",
                "Y6 Hot",
                "Y6 Power",
                "Y6 Sculpt & Flow",
                "Y6 Mix",
                "Y6 Signature"
            ]
        case .strength:
            return [
                "Full Body",
                "Upper Body",
                "Lower Body",
                "Push",
                "Pull",
                "Legs",
                "Glutes & Hamstrings",
                "Back & Biceps",
                "Chest & Triceps",
                "Shoulders & Arms",
                "Core & Glutes",
                "Strength & Conditioning"
            ]
        }
    }

    var defaultFormat: String {
        switch self {
        case .solidcore: return "Signature50"
        case .lifeTime: return "GTX"
        case .barrys: return "Run x Lift"
        case .handleBar: return "CYCLE (45 min)"
        case .yogaSix: return "Y6 Power"
        case .strength: return "Full Body"
        }
    }

    var sfSymbol: String {
        switch self {
        case .solidcore: return "figure.pilates"
        case .lifeTime: return "flame.fill"
        case .barrys: return "figure.run"
        case .handleBar: return "figure.indoor.cycle"
        case .yogaSix: return "figure.yoga"
        case .strength: return "dumbbell.fill"
        }
    }

    var filenamePrefix: String {
        switch self {
        case .solidcore: return "solidcore"
        case .lifeTime: return "lifetime"
        case .barrys: return "barrys"
        case .handleBar: return "handlebar"
        case .yogaSix: return "yogasix"
        case .strength: return "strength"
        }
    }
}

enum SolidcoreMuscleFocusPresets {
    static let lowerBody: [String] = [
        "Center Glutes",
        "Outer Glutes",
        "Hamstrings",
        "Inner Thighs",
        "Quads"
    ]

    static let upperBody: [String] = [
        "Back",
        "Chest",
        "Shoulders",
        "Biceps",
        "Triceps"
    ]

    static let quickPresets: [String] = [
        "Center Glutes + Back",
        "Outer Glutes + Shoulders",
        "Hamstrings + Triceps",
        "Inner Thighs + Chest",
        "Center Glutes + Biceps",
        "Full Body",
        "Core + Obliques + Upper Body",
        "Core + Obliques + Lower Body"
    ]

    static func format(lower: String?, upper: String?, includeCoreAndObliques: Bool) -> String {
        var parts: [String] = []
        if includeCoreAndObliques {
            parts.append("Core + Obliques")
        }
        if let lower, !lower.isEmpty {
            parts.append(lower)
        }
        if let upper, !upper.isEmpty {
            parts.append(upper)
        }
        return parts.joined(separator: " · ")
    }
}

enum BarrysMuscleFocusPresets {
    static let weeklySplit: [String] = [
        "Arms & Abs",
        "Full Body (Lower Focus)",
        "Chest, Back & Abs",
        "Abs & Ass",
        "Total Body",
        "Full Body (Upper Focus)",
        "Legs & Glutes"
    ]
}

@MainActor
final class RecentSelectionsStore: ObservableObject {
    static let shared = RecentSelectionsStore()

    private let maxItems = 6
    private let defaults = UserDefaults.standard

    @Published private var formatsByStudio: [StudioType: [String]] = [:]
    @Published private var muscleFocusesByStudio: [StudioType: [String]] = [:]

    private init() {
        for studio in StudioType.allCases {
            formatsByStudio[studio] = defaults.stringArray(forKey: formatKey(for: studio)) ?? []
            muscleFocusesByStudio[studio] = defaults.stringArray(forKey: muscleFocusKey(for: studio)) ?? []
        }
    }

    func formats(for studio: StudioType) -> [String] {
        formatsByStudio[studio] ?? []
    }

    func muscleFocuses(for studio: StudioType) -> [String] {
        muscleFocusesByStudio[studio] ?? []
    }

    func recordFormat(_ value: String, for studio: StudioType) {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let updated = insert(trimmed, into: formatsByStudio[studio] ?? [])
        formatsByStudio[studio] = updated
        defaults.set(updated, forKey: formatKey(for: studio))
    }

    func recordMuscleFocus(_ value: String, for studio: StudioType = .solidcore) {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let updated = insert(trimmed, into: muscleFocusesByStudio[studio] ?? [])
        muscleFocusesByStudio[studio] = updated
        defaults.set(updated, forKey: muscleFocusKey(for: studio))
    }

    private func insert(_ value: String, into existing: [String]) -> [String] {
        var updated = existing.filter { $0.caseInsensitiveCompare(value) != .orderedSame }
        updated.insert(value, at: 0)
        return Array(updated.prefix(maxItems))
    }

    private func formatKey(for studio: StudioType) -> String {
        switch studio {
        case .solidcore: return "recent_solidcore_formats"
        case .lifeTime: return "recent_lifetime_formats"
        case .barrys: return "recent_barrys_formats"
        case .handleBar: return "recent_handlebar_formats"
        case .yogaSix: return "recent_yogasix_formats"
        case .strength: return "recent_strength_formats"
        }
    }

    private func muscleFocusKey(for studio: StudioType) -> String {
        switch studio {
        case .solidcore: return "recent_muscle_focuses"
        default: return "recent_\(studio.rawValue)_muscle_focuses"
        }
    }
}
