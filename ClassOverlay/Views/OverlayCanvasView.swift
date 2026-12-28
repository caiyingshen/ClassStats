import SwiftUI

struct OverlayCanvasView: View {
    let configuration: OverlayConfiguration

    private var primaryColor: Color {
        configuration.colorScheme.primaryColor(for: configuration.studio)
    }

    private var secondaryColor: Color {
        configuration.colorScheme.secondaryColor(for: configuration.studio)
    }

    private var labelColor: Color {
        configuration.colorScheme.labelColor(for: configuration.studio)
    }

    private var shadowColor: Color {
        configuration.colorScheme.shadowColor(enabled: configuration.showShadow)
    }

    var body: some View {
        Group {
            switch configuration.layout {
            case .stacked:
                stackedLayout
            case .horizontal:
                horizontalLayout
            case .minimal:
                minimalLayout
            }
        }
        .shadow(color: shadowColor, radius: configuration.showShadow ? 6 : 0, x: 0, y: 2)
    }

    // MARK: - Stacked Layout (Classic Strava Vertical)

    private var stackedLayout: some View {
        VStack(alignment: .center, spacing: 18) {
            VStack(spacing: 5) {
                if configuration.showWordmark {
                    brandMark(height: 22, textSize: 13)
                }

                Text(configuration.effectiveClassFormat)
                    .font(configuration.fontStyle.font(size: 28, weight: .bold))
                    .foregroundStyle(primaryColor)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                if configuration.studio.includesMuscleFocus && !configuration.effectiveMuscleFocus.isEmpty {
                    Text(configuration.effectiveMuscleFocus.uppercased())
                        .font(configuration.fontStyle.font(size: 11, weight: .semibold))
                        .tracking(1.6)
                        .foregroundStyle(secondaryColor)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 1)
                }
            }

            // Heart Rate + Max HR + Calories (+ optional Sets)
            if configuration.displaysMaxHeartRate || configuration.displaysSets {
                VStack(spacing: 14) {
                    HStack(alignment: .firstTextBaseline, spacing: 28) {
                        stackedStatBlock(
                            label: "AVG HR",
                            value: configuration.effectiveHeartRate,
                            unit: "BPM"
                        )
                        if configuration.displaysMaxHeartRate {
                            stackedStatBlock(
                                label: "MAX HR",
                                value: configuration.effectiveMaxHeartRate,
                                unit: "BPM"
                            )
                        }
                    }

                    HStack(alignment: .firstTextBaseline, spacing: 28) {
                        stackedStatBlock(
                            label: "CALORIES",
                            value: configuration.effectiveCalories,
                            unit: "KCAL"
                        )
                        if configuration.displaysSets {
                            stackedStatBlock(
                                label: "SETS",
                                value: configuration.effectiveTotalSets,
                                unit: "TOTAL"
                            )
                        }
                    }
                }
            } else {
                HStack(alignment: .firstTextBaseline, spacing: 30) {
                    stackedStatBlock(
                        label: "AVG HR",
                        value: configuration.effectiveHeartRate,
                        unit: "BPM"
                    )
                    stackedStatBlock(
                        label: "CALORIES",
                        value: configuration.effectiveCalories,
                        unit: "KCAL"
                    )
                }
            }

            if configuration.hasStrengthHighlights {
                VStack(spacing: 4) {
                    if !configuration.effectiveTopLift.isEmpty {
                        highlightLine(label: "TOP LIFT", value: configuration.effectiveTopLift, alignment: .center)
                    }
                    if !configuration.effectivePRNote.isEmpty {
                        highlightLine(label: "PR", value: configuration.effectivePRNote, alignment: .center)
                    }
                }
            }

            // Class Time & Optional Date
            VStack(spacing: 3) {
                Text(configuration.studio.isStrengthMode ? "WORKOUT TIME" : "CLASS TIME")
                    .font(configuration.fontStyle.font(size: 10, weight: .semibold))
                    .tracking(1.8)
                    .foregroundStyle(labelColor)

                Text(configuration.formattedClassTime.uppercased())
                    .font(configuration.fontStyle.font(size: 18, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(primaryColor)

                if configuration.showDate {
                    Text(configuration.formattedDate)
                        .font(configuration.fontStyle.font(size: 10, weight: .medium))
                        .tracking(1.6)
                        .foregroundStyle(secondaryColor)
                        .padding(.top, 2)
                }
            }
        }
        .frame(maxWidth: 320)
    }

    // MARK: - Horizontal Bar Layout (Story Bottom Strip)

    private var horizontalLayout: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    if configuration.showWordmark {
                        brandMark(height: 18, textSize: 11)
                    }
                    Text(configuration.effectiveClassFormat)
                        .font(configuration.fontStyle.font(size: 20, weight: .bold))
                        .foregroundStyle(primaryColor)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 16)

                if configuration.showDate {
                    Text(configuration.formattedDate)
                        .font(configuration.fontStyle.font(size: 10, weight: .semibold))
                        .tracking(1.4)
                        .foregroundStyle(secondaryColor)
                }
            }

            if configuration.studio.includesMuscleFocus && !configuration.effectiveMuscleFocus.isEmpty {
                Text(configuration.effectiveMuscleFocus.uppercased())
                    .font(configuration.fontStyle.font(size: 10, weight: .semibold))
                    .tracking(1.5)
                    .foregroundStyle(secondaryColor)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Rectangle()
                .fill(secondaryColor.opacity(0.35))
                .frame(height: 1)

            if configuration.displaysMaxHeartRate || configuration.displaysSets {
                HStack(alignment: .top, spacing: 18) {
                    horizontalStatBlock(label: "AVG HR", value: configuration.effectiveHeartRate, unit: "bpm")
                    if configuration.displaysMaxHeartRate {
                        horizontalStatBlock(label: "MAX HR", value: configuration.effectiveMaxHeartRate, unit: "bpm")
                    }
                    horizontalStatBlock(label: "CALORIES", value: configuration.effectiveCalories, unit: "kcal")
                }

                HStack(alignment: .top, spacing: 18) {
                    horizontalStatBlock(label: "TIME", value: configuration.formattedClassTime, unit: nil)
                        .layoutPriority(1)
                    if configuration.displaysSets {
                        horizontalStatBlock(label: "SETS", value: configuration.effectiveTotalSets, unit: nil)
                    }
                }
            } else {
                HStack(alignment: .top, spacing: 14) {
                    horizontalStatBlock(label: "AVG HR", value: configuration.effectiveHeartRate, unit: "bpm")
                    horizontalStatBlock(label: "CALORIES", value: configuration.effectiveCalories, unit: "kcal")
                    horizontalStatBlock(label: "TIME", value: configuration.formattedClassTime, unit: nil)
                        .layoutPriority(1)
                }
            }

            if configuration.hasStrengthHighlights {
                VStack(alignment: .leading, spacing: 3) {
                    if !configuration.effectiveTopLift.isEmpty {
                        highlightLine(label: "TOP LIFT", value: configuration.effectiveTopLift, alignment: .leading)
                    }
                    if !configuration.effectivePRNote.isEmpty {
                        highlightLine(label: "PR", value: configuration.effectivePRNote, alignment: .leading)
                    }
                }
                .padding(.top, 2)
            }
        }
        .frame(maxWidth: 340, alignment: .leading)
    }

    // MARK: - Minimal Corner Layout

    private var minimalLayout: some View {
        VStack(alignment: .leading, spacing: 8) {
            if configuration.showWordmark {
                brandMark(height: 18, textSize: 11)
            }

            Text(configuration.effectiveClassFormat)
                .font(configuration.fontStyle.font(size: 22, weight: .bold))
                .foregroundStyle(primaryColor)
                .fixedSize(horizontal: false, vertical: true)

            if configuration.studio.includesMuscleFocus && !configuration.effectiveMuscleFocus.isEmpty {
                Text(configuration.effectiveMuscleFocus)
                    .font(configuration.fontStyle.font(size: 12, weight: .medium))
                    .foregroundStyle(secondaryColor)
                    .fixedSize(horizontal: false, vertical: true)
            }

            VStack(alignment: .leading, spacing: 4) {
                minimalMetricRow(label: "HR", value: "\(configuration.effectiveHeartRate) bpm")
                if configuration.displaysMaxHeartRate {
                    minimalMetricRow(label: "MAX", value: "\(configuration.effectiveMaxHeartRate) bpm")
                }
                minimalMetricRow(label: "CAL", value: "\(configuration.effectiveCalories) kcal")
                if configuration.displaysSets {
                    minimalMetricRow(label: "SETS", value: configuration.effectiveTotalSets)
                }
                if configuration.studio.isStrengthMode && !configuration.effectiveTopLift.isEmpty {
                    minimalMetricRow(label: "TOP", value: configuration.effectiveTopLift)
                }
                if configuration.studio.isStrengthMode && !configuration.effectivePRNote.isEmpty {
                    minimalMetricRow(label: "PR", value: configuration.effectivePRNote)
                }
                minimalMetricRow(label: "TIME", value: configuration.formattedClassTime)
                if configuration.showDate {
                    minimalMetricRow(label: "DATE", value: configuration.formattedDate)
                }
            }
            .padding(.top, 2)
        }
        .frame(maxWidth: 280, alignment: .leading)
    }

    // MARK: - Shared Components

    @ViewBuilder
    private func brandMark(height: CGFloat, textSize: CGFloat) -> some View {
        if let customLogo = configuration.customLogo {
            if configuration.tintCustomLogo {
                Image(uiImage: customLogo)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(height: height)
                    .foregroundStyle(primaryColor)
            } else {
                Image(uiImage: customLogo)
                    .resizable()
                    .scaledToFit()
                    .frame(height: height)
            }
        } else {
            wordmarkText(size: textSize)
        }
    }

    private func wordmarkText(size: CGFloat) -> some View {
        let font: Font
        let tracking: CGFloat
        switch configuration.studio {
        case .solidcore:
            font = .system(size: size, weight: .semibold, design: .rounded)
            tracking = 1.4
        case .lifeTime:
            font = .system(size: size, weight: .bold, design: .default)
            tracking = 2.8
        case .barrys:
            font = .custom("AvenirNextCondensed-Bold", size: size + 2)
            tracking = 2.0
        case .handleBar:
            font = .system(size: size, weight: .bold, design: .default)
            tracking = 2.0
        case .yogaSix:
            font = .system(size: size, weight: .medium, design: .rounded)
            tracking = 3.2
        case .strength:
            font = .system(size: size, weight: .bold, design: .default)
            tracking = 2.4
        }

        return Text(configuration.effectiveHeaderWordmark)
            .font(font)
            .tracking(tracking)
            .foregroundStyle(labelColor)
    }

    private func highlightLine(label: String, value: String, alignment: HorizontalAlignment) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(label)
                .font(configuration.fontStyle.font(size: 9, weight: .semibold))
                .tracking(1.4)
                .foregroundStyle(labelColor)
            Text(value)
                .font(configuration.fontStyle.font(size: 12, weight: .semibold))
                .foregroundStyle(primaryColor)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: alignment == .leading ? .infinity : nil, alignment: alignment == .leading ? .leading : .center)
    }

    private func stackedStatBlock(label: String, value: String, unit: String) -> some View {
        VStack(spacing: 2) {
            Text(label)
                .font(configuration.fontStyle.font(size: 10, weight: .semibold))
                .tracking(1.8)
                .foregroundStyle(labelColor)

            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(value)
                    .font(configuration.fontStyle.font(size: 38, weight: .bold))
                    .monospacedDigit()
                    .foregroundStyle(primaryColor)
                Text(unit)
                    .font(configuration.fontStyle.font(size: 11, weight: .semibold))
                    .tracking(0.8)
                    .foregroundStyle(secondaryColor)
            }
        }
    }

    private func horizontalStatBlock(label: String, value: String, unit: String?) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(configuration.fontStyle.font(size: 9, weight: .semibold))
                .tracking(1.4)
                .foregroundStyle(labelColor)

            if let unit {
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text(value)
                        .font(configuration.fontStyle.font(size: 18, weight: .bold))
                        .monospacedDigit()
                        .foregroundStyle(primaryColor)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    Text(unit)
                        .font(configuration.fontStyle.font(size: 10, weight: .medium))
                        .foregroundStyle(secondaryColor)
                        .lineLimit(1)
                }
            } else {
                Text(value)
                    .font(configuration.fontStyle.font(size: 15, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(primaryColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
    }

    private func minimalMetricRow(label: String, value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(label)
                .font(configuration.fontStyle.font(size: 10, weight: .semibold))
                .tracking(1.2)
                .foregroundStyle(labelColor)
                .frame(width: 44, alignment: .leading)

            Text(value)
                .font(configuration.fontStyle.font(size: 14, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(primaryColor)
        }
    }
}

/// Subtle transparency checkerboard used strictly for the live preview backdrop.
struct CheckerboardBackdrop: View {
    var squareSize: CGFloat = 14

    var body: some View {
        Canvas { context, size in
            let cols = Int(ceil(size.width / squareSize))
            let rows = Int(ceil(size.height / squareSize))
            let light = Color(white: 0.22)
            let dark = Color(white: 0.16)

            for row in 0..<rows {
                for col in 0..<cols {
                    let isLight = (row + col).isMultiple(of: 2)
                    let rect = CGRect(
                        x: CGFloat(col) * squareSize,
                        y: CGFloat(row) * squareSize,
                        width: squareSize,
                        height: squareSize
                    )
                    context.fill(Path(rect), with: .color(isLight ? light : dark))
                }
            }
        }
    }
}
