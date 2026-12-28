import SwiftUI

struct ClassFormatPickerSheet: View {
    let studio: StudioType
    @Binding var selectedFormat: String
    @ObservedObject var recents: RecentSelectionsStore
    @Environment(\.dismiss) private var dismiss

    @State private var customText: String = ""

    var body: some View {
        NavigationStack {
            List {
                Section(studio.isStrengthMode ? "Custom Split" : "Custom Format") {
                    HStack {
                        TextField(studio.isStrengthMode ? "e.g. Legs & Glutes" : "Enter class format...", text: $customText)
                            .textInputAutocapitalization(.words)
                            .submitLabel(.done)
                            .onSubmit(applyCustom)

                        if !customText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            Button("Use") {
                                applyCustom()
                            }
                            .fontWeight(.semibold)
                        }
                    }
                }

                let recentFormats = recents.formats(for: studio)
                if !recentFormats.isEmpty {
                    Section("Recent") {
                        ForEach(recentFormats, id: \.self) { item in
                            selectionRow(item)
                        }
                    }
                }

                Section("\(studio.displayName) Presets") {
                    ForEach(studio.presetFormats, id: \.self) { format in
                        selectionRow(format)
                    }
                }
            }
            .navigationTitle(studio.formatFieldLabel)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .onAppear {
                customText = selectedFormat
            }
        }
    }

    private func selectionRow(_ value: String) -> some View {
        Button {
            selectedFormat = value
            recents.recordFormat(value, for: studio)
            dismiss()
        } label: {
            HStack {
                Text(value)
                    .foregroundStyle(.primary)
                Spacer()
                if value == selectedFormat {
                    Image(systemName: "checkmark")
                        .fontWeight(.semibold)
                        .foregroundStyle(studio.accentColor)
                }
            }
        }
    }

    private func applyCustom() {
        let trimmed = customText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        selectedFormat = trimmed
        recents.recordFormat(trimmed, for: studio)
        dismiss()
    }
}

struct MuscleFocusPickerSheet: View {
    let studio: StudioType
    @Binding var selectedMuscleFocus: String
    @ObservedObject var recents: RecentSelectionsStore
    @Environment(\.dismiss) private var dismiss

    @State private var selectedLower: String?
    @State private var selectedUpper: String?
    @State private var includeCoreAndObliques: Bool = false
    @State private var customText: String = ""

    var body: some View {
        NavigationStack {
            List {
                if studio == .solidcore {
                    Section {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Lower Body")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                            chipGrid(items: SolidcoreMuscleFocusPresets.lowerBody, selection: $selectedLower)

                            Text("Upper Body")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                                .padding(.top, 4)
                            chipGrid(items: SolidcoreMuscleFocusPresets.upperBody, selection: $selectedUpper)

                            Toggle("Include Core + Obliques", isOn: $includeCoreAndObliques)
                                .font(.subheadline)
                                .padding(.top, 4)

                            let built = SolidcoreMuscleFocusPresets.format(
                                lower: selectedLower,
                                upper: selectedUpper,
                                includeCoreAndObliques: includeCoreAndObliques
                            )
                            if !built.isEmpty {
                                Button {
                                    apply(built)
                                } label: {
                                    Text("Use \"\(built)\"")
                                        .font(.subheadline.weight(.semibold))
                                        .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(studio.accentColor)
                                .padding(.top, 4)
                            }
                        }
                        .padding(.vertical, 4)
                    } header: {
                        Text("Build Daily Focus")
                    }
                }

                Section("Custom") {
                    HStack {
                        TextField(studio == .barrys ? "e.g. Arms & Abs" : "e.g. Center Glutes + Back", text: $customText)
                            .textInputAutocapitalization(.words)
                            .submitLabel(.done)
                            .onSubmit { apply(customText) }

                        if !customText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            Button("Use") {
                                apply(customText)
                            }
                            .fontWeight(.semibold)
                        }
                    }
                }

                let recentItems = recents.muscleFocuses(for: studio)
                if !recentItems.isEmpty {
                    Section("Recent") {
                        ForEach(recentItems, id: \.self) { item in
                            selectionRow(item)
                        }
                    }
                }

                Section(studio == .barrys ? "Barry's Weekly Split" : "Quick Presets") {
                    let presets = studio == .barrys
                        ? BarrysMuscleFocusPresets.weeklySplit
                        : SolidcoreMuscleFocusPresets.quickPresets
                    ForEach(presets, id: \.self) { preset in
                        selectionRow(preset)
                    }
                }
            }
            .navigationTitle("Muscle Focus")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .onAppear {
                customText = selectedMuscleFocus
            }
        }
    }

    private func chipGrid(items: [String], selection: Binding<String?>) -> some View {
        FlowLayout(spacing: 8) {
            ForEach(items, id: \.self) { item in
                let isSelected = selection.wrappedValue == item
                Button {
                    selection.wrappedValue = isSelected ? nil : item
                } label: {
                    Text(item)
                        .font(.subheadline.weight(.medium))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(isSelected ? studio.accentColor : Color(uiColor: .secondarySystemFill))
                        .foregroundStyle(isSelected ? .white : .primary)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func selectionRow(_ value: String) -> some View {
        Button {
            apply(value)
        } label: {
            HStack {
                Text(value)
                    .foregroundStyle(.primary)
                Spacer()
                if value == selectedMuscleFocus {
                    Image(systemName: "checkmark")
                        .fontWeight(.semibold)
                        .foregroundStyle(studio.accentColor)
                }
            }
        }
    }

    private func apply(_ value: String) {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        selectedMuscleFocus = trimmed
        recents.recordMuscleFocus(trimmed, for: studio)
        dismiss()
    }
}

/// Simple wrapping horizontal layout for muscle focus chips.
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX + size.width > maxWidth, currentX > 0 {
                currentX = 0
                currentY += rowHeight + spacing
                rowHeight = 0
            }
            currentX += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return CGSize(width: maxWidth, height: currentY + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var currentX = bounds.minX
        var currentY = bounds.minY
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX + size.width > bounds.maxX, currentX > bounds.minX {
                currentX = bounds.minX
                currentY += rowHeight + spacing
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: currentX, y: currentY), proposal: .unspecified)
            currentX += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
