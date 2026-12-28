import Foundation
import SwiftUI
import UIKit

enum OverlayLayout: String, CaseIterable, Identifiable {
    case stacked
    case horizontal
    case minimal

    var id: String { rawValue }

    var label: String {
        switch self {
        case .stacked: return "Stacked"
        case .horizontal: return "Bar"
        case .minimal: return "Compact"
        }
    }

    var symbol: String {
        switch self {
        case .stacked: return "square.stack.3d.down.right"
        case .horizontal: return "rectangle.split.3x1"
        case .minimal: return "rectangle.leadinghalf.inset.filled"
        }
    }
}

enum OverlayColorScheme: String, CaseIterable, Identifiable {
    case white
    case black
    case studioAccent

    var id: String { rawValue }

    var label: String {
        switch self {
        case .white: return "White"
        case .black: return "Black"
        case .studioAccent: return "Accent"
        }
    }

    func primaryColor(for studio: StudioType) -> Color {
        switch self {
        case .white: return .white
        case .black: return Color(white: 0.08)
        case .studioAccent: return studio.accentColor
        }
    }

    func secondaryColor(for studio: StudioType) -> Color {
        switch self {
        case .white: return Color.white.opacity(0.76)
        case .black: return Color.black.opacity(0.60)
        case .studioAccent: return Color.white.opacity(0.88)
        }
    }

    func labelColor(for studio: StudioType) -> Color {
        switch self {
        case .white: return Color.white.opacity(0.68)
        case .black: return Color.black.opacity(0.55)
        case .studioAccent: return studio.accentColor.opacity(0.92)
        }
    }

    func shadowColor(enabled: Bool) -> Color {
        guard enabled else { return .clear }
        switch self {
        case .white, .studioAccent:
            return Color.black.opacity(0.45)
        case .black:
            return Color.white.opacity(0.35)
        }
    }

    var swatchColor: Color {
        switch self {
        case .white: return .white
        case .black: return Color(white: 0.1)
        case .studioAccent: return .solidcoreBlue
        }
    }
}

enum TimeDisplayStyle: String, CaseIterable, Identifiable {
    case startAndDuration
    case timeRange
    case startOnly

    var id: String { rawValue }

    var label: String {
        switch self {
        case .startAndDuration: return "Start + Min"
        case .timeRange: return "Range"
        case .startOnly: return "Start Only"
        }
    }
}

enum OverlayFontStyle: String, CaseIterable, Identifiable {
    case clean
    case rounded
    case condensed
    case serif
    case mono

    var id: String { rawValue }

    var label: String {
        switch self {
        case .clean: return "Clean"
        case .rounded: return "Rounded"
        case .condensed: return "Condensed"
        case .serif: return "Serif"
        case .mono: return "Mono"
        }
    }

    func font(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        switch self {
        case .clean:
            return .system(size: size, weight: weight, design: .default)
        case .rounded:
            return .system(size: size, weight: weight, design: .rounded)
        case .condensed:
            let name: String
            switch weight {
            case .bold, .heavy, .black:
                name = "AvenirNextCondensed-Bold"
            case .semibold, .medium:
                name = "AvenirNextCondensed-DemiBold"
            default:
                name = "AvenirNextCondensed-Regular"
            }
            return .custom(name, size: size)
        case .serif:
            return .system(size: size, weight: weight, design: .serif)
        case .mono:
            return .system(size: size, weight: weight, design: .monospaced)
        }
    }
}

enum PreviewBackdrop: String, CaseIterable, Identifiable {
    case checkerboard
    case dark
    case light
    case photo

    var id: String { rawValue }

    var label: String {
        switch self {
        case .checkerboard: return "Clear"
        case .dark: return "Dark"
        case .light: return "Light"
        case .photo: return "Photo"
        }
    }
}

struct OverlayConfiguration {
    var studio: StudioType
    var classFormat: String
    var muscleFocus: String
    var averageHeartRate: String
    var maxHeartRate: String = ""
    var caloriesBurned: String
    var startDate: Date
    var endDate: Date
    var layout: OverlayLayout = .horizontal
    var fontStyle: OverlayFontStyle = .mono
    var colorScheme: OverlayColorScheme = .white
    var timeStyle: TimeDisplayStyle = .startAndDuration
    var showShadow: Bool = true
    var showDate: Bool = true
    var showWordmark: Bool = true
    var showMaxHeartRate: Bool = false
    var gymName: String = ""
    var totalSets: String = ""
    var topLift: String = ""
    var prNote: String = ""
    var customLogo: UIImage? = nil
    var tintCustomLogo: Bool = true

    var durationMinutes: Int {
        max(1, Int(round(endDate.timeIntervalSince(startDate) / 60)))
    }

    var formattedClassTime: String {
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "h:mm a"

        switch timeStyle {
        case .startAndDuration:
            return "\(timeFormatter.string(from: startDate)) · \(durationMinutes) min"
        case .timeRange:
            let startShort = DateFormatter()
            let samePeriod = Calendar.current.component(.hour, from: startDate) / 12
                == Calendar.current.component(.hour, from: endDate) / 12
            startShort.dateFormat = samePeriod ? "h:mm" : "h:mm a"
            return "\(startShort.string(from: startDate))–\(timeFormatter.string(from: endDate))"
        case .startOnly:
            return timeFormatter.string(from: startDate)
        }
    }

    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        return formatter.string(from: startDate).uppercased()
    }

    var effectiveHeartRate: String {
        let trimmed = averageHeartRate.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "--" : trimmed
    }

    var effectiveMaxHeartRate: String {
        let trimmed = maxHeartRate.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "--" : trimmed
    }

    var effectiveCalories: String {
        let trimmed = caloriesBurned.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "--" : trimmed
    }

    var effectiveClassFormat: String {
        let trimmed = classFormat.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? studio.defaultFormat : trimmed
    }

    var effectiveMuscleFocus: String {
        muscleFocus.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var effectiveGymName: String {
        gymName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var effectiveTotalSets: String {
        totalSets.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var effectiveTopLift: String {
        topLift.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var effectivePRNote: String {
        prNote.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var effectiveHeaderWordmark: String {
        if studio.isStrengthMode && !effectiveGymName.isEmpty {
            return "\(studio.wordmark) · \(effectiveGymName.uppercased())"
        }
        return studio.wordmark
    }

    var hasStrengthHighlights: Bool {
        studio.isStrengthMode && (!effectiveTopLift.isEmpty || !effectivePRNote.isEmpty)
    }

    var displaysMaxHeartRate: Bool {
        showMaxHeartRate
    }

    var displaysSets: Bool {
        studio.isStrengthMode && !effectiveTotalSets.isEmpty
    }
}
