import PhotosUI
import SwiftUI
import UIKit

struct OverlayEditorView: View {
    let workout: WorkoutRecord
    @ObservedObject private var recents = RecentSelectionsStore.shared
    @ObservedObject private var logoStore = StudioLogoStore.shared

    @State private var config: OverlayConfiguration
    @State private var previewBackdrop: PreviewBackdrop = .checkerboard
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var selectedLogoItem: PhotosPickerItem?
    @State private var previewPhoto: UIImage?

    @State private var showFormatPicker = false
    @State private var showMuscleFocusPicker = false
    @State private var showEditStats = false

    @State private var isSaving = false
    @State private var toastMessage: String?
    @State private var toastIsError = false
    @State private var shareFileURL: URL?
    @State private var showShareSheet = false

    init(workout: WorkoutRecord) {
        self.workout = workout
        let studio = workout.suggestedStudio
        let initialFormat = RecentSelectionsStore.shared.formats(for: studio).first ?? studio.defaultFormat
        let initialMuscleFocus = RecentSelectionsStore.shared.muscleFocuses(for: studio).first ?? studio.defaultMuscleFocus

        _config = State(
            initialValue: OverlayConfiguration(
                studio: studio,
                classFormat: initialFormat,
                muscleFocus: initialMuscleFocus,
                averageHeartRate: workout.averageHeartRateBPM.map { "\(Int(round($0)))" } ?? "",
                maxHeartRate: workout.maxHeartRateBPM.map { "\(Int(round($0)))" } ?? "",
                caloriesBurned: workout.activeCaloriesKcal.map { "\(Int(round($0)))" } ?? "",
                startDate: workout.startDate,
                endDate: workout.endDate,
                showMaxHeartRate: studio.isStrengthMode,
                customLogo: StudioLogoStore.shared.logo(for: studio)
            )
        )
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                previewSection
                studioSelector
                classDetailsSection
                if config.studio.isStrengthMode {
                    strengthDetailsSection
                }
                styleSection
                Spacer(minLength: 100)
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
        }
        .background(Color.appBackground)
        .navigationTitle("Create Overlay")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            exportActionBar
        }
        .overlay(alignment: .top) {
            if let toastMessage {
                toastBanner(message: toastMessage, isError: toastIsError)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .padding(.top, 8)
            }
        }
        .sheet(isPresented: $showFormatPicker) {
            ClassFormatPickerSheet(
                studio: config.studio,
                selectedFormat: $config.classFormat,
                recents: recents
            )
        }
        .sheet(isPresented: $showMuscleFocusPicker) {
            MuscleFocusPickerSheet(
                studio: config.studio,
                selectedMuscleFocus: $config.muscleFocus,
                recents: recents
            )
        }
        .sheet(isPresented: $showShareSheet, onDismiss: {
            shareFileURL = nil
        }) {
            if let shareFileURL {
                ShareSheet(items: [shareFileURL])
            }
        }
        .onChange(of: selectedPhotoItem) { _, newItem in
            guard let newItem else { return }
            Task {
                if let data = try? await newItem.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    previewPhoto = image
                    previewBackdrop = .photo
                }
            }
        }
        .onChange(of: selectedLogoItem) { _, newItem in
            guard let newItem else { return }
            Task {
                if let data = try? await newItem.loadTransferable(type: Data.self) {
                    logoStore.saveLogo(data: data, for: config.studio)
                    config.customLogo = logoStore.logo(for: config.studio)
                    config.showWordmark = true
                    showToast("Updated \(config.studio.displayName) logo", isError: false)
                }
            }
        }
    }

    // MARK: - Live Preview Canvas

    private var previewSection: some View {
        VStack(spacing: 10) {
            OverlayCanvasView(configuration: config)
                .padding(.horizontal, 18)
                .padding(.vertical, 24)
                .frame(maxWidth: .infinity, minHeight: 280)
                .background {
                    backdropView
                }
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
                )

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    ForEach(PreviewBackdrop.allCases) { backdrop in
                        if backdrop == .photo {
                            PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                                backdropChip(backdrop)
                            }
                        } else {
                            Button {
                                previewBackdrop = backdrop
                            } label: {
                                backdropChip(backdrop)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    Spacer()
                }

                Text("Preview backdrop only — exported PNG is always transparent.")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .padding(.leading, 4)
            }
        }
    }

    @ViewBuilder
    private var backdropView: some View {
        switch previewBackdrop {
        case .checkerboard:
            CheckerboardBackdrop()
        case .dark:
            LinearGradient(
                colors: [Color(white: 0.12), Color(white: 0.04)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .light:
            LinearGradient(
                colors: [Color(white: 0.94), Color(white: 0.84)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .photo:
            if let previewPhoto {
                Image(uiImage: previewPhoto)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipped()
            } else {
                CheckerboardBackdrop()
            }
        }
    }

    private func backdropChip(_ backdrop: PreviewBackdrop) -> some View {
        let isActive = previewBackdrop == backdrop
        return HStack(spacing: 4) {
            if backdrop == .photo {
                Image(systemName: "photo")
                    .font(.system(size: 10, weight: .semibold))
            }
            Text(backdrop.label)
                .font(.caption.weight(.semibold))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(isActive ? Color.primary : Color(uiColor: .secondarySystemGroupedBackground))
        .foregroundStyle(isActive ? Color(uiColor: .systemBackground) : .primary)
        .clipShape(Capsule())
    }

    // MARK: - Studio Selector

    private var studioSelector: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(StudioType.allCases) { studio in
                    let isSelected = config.studio == studio
                    Button {
                        selectStudio(studio)
                    } label: {
                        HStack(spacing: 6) {
                            Circle()
                                .fill(isSelected ? Color.white.opacity(0.9) : studio.accentColor)
                                .frame(width: 7, height: 7)
                            Text(studio.displayName)
                                .font(.subheadline.weight(.semibold))
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(isSelected ? studio.accentColor : Color(uiColor: .secondarySystemGroupedBackground))
                        .foregroundStyle(isSelected ? .white : .primary)
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func selectStudio(_ newStudio: StudioType) {
        guard newStudio != config.studio else { return }
        withAnimation(.easeInOut(duration: 0.2)) {
            config.studio = newStudio
            config.classFormat = recents.formats(for: newStudio).first ?? newStudio.defaultFormat
            config.muscleFocus = recents.muscleFocuses(for: newStudio).first ?? newStudio.defaultMuscleFocus
            config.showMaxHeartRate = newStudio.isStrengthMode
            config.customLogo = logoStore.logo(for: newStudio)
        }
    }

    // MARK: - Class Details

    private var classDetailsSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionHeader(config.studio.isStrengthMode ? "WORKOUT DETAILS" : "CLASS DETAILS")

            VStack(spacing: 0) {
                Button {
                    showFormatPicker = true
                } label: {
                    detailRow(title: config.studio.formatFieldLabel, value: config.effectiveClassFormat, showChevron: true)
                }
                .buttonStyle(.plain)

                if config.studio.includesMuscleFocus {
                    Divider().padding(.leading, 16)
                    Button {
                        showMuscleFocusPicker = true
                    } label: {
                        detailRow(
                            title: "Muscle Focus",
                            value: config.effectiveMuscleFocus.isEmpty ? "Select focus" : config.effectiveMuscleFocus,
                            showChevron: true
                        )
                    }
                    .buttonStyle(.plain)
                }

                Divider().padding(.leading, 16)
                HStack {
                    Text("Time Format")
                        .font(.subheadline)
                        .foregroundStyle(.primary)
                    Spacer()
                    Picker("Time Format", selection: $config.timeStyle) {
                        ForEach(TimeDisplayStyle.allCases) { style in
                            Text(style.label).tag(style)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(config.studio.accentColor)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)

                Divider().padding(.leading, 16)
                DisclosureGroup(isExpanded: $showEditStats) {
                    VStack(spacing: 12) {
                        HStack {
                            Text("Avg HR (BPM)")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Spacer()
                            TextField("e.g. 142", text: $config.averageHeartRate)
                                .keyboardType(.numberPad)
                                .multilineTextAlignment(.trailing)
                                .frame(width: 90)
                                .textFieldStyle(.roundedBorder)
                        }

                        HStack {
                            Text("Max HR (BPM)")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Spacer()
                            TextField("e.g. 168", text: $config.maxHeartRate)
                                .keyboardType(.numberPad)
                                .multilineTextAlignment(.trailing)
                                .frame(width: 90)
                                .textFieldStyle(.roundedBorder)
                        }

                        HStack {
                            Text("Calories (kcal)")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Spacer()
                            TextField("e.g. 320", text: $config.caloriesBurned)
                                .keyboardType(.numberPad)
                                .multilineTextAlignment(.trailing)
                                .frame(width: 90)
                                .textFieldStyle(.roundedBorder)
                        }

                        DatePicker("Start Time", selection: $config.startDate, displayedComponents: [.date, .hourAndMinute])
                            .font(.subheadline)

                        DatePicker("End Time", selection: $config.endDate, in: config.startDate..., displayedComponents: [.hourAndMinute])
                            .font(.subheadline)
                    }
                    .padding(.top, 8)
                } label: {
                    HStack {
                        Text("Workout Stats")
                            .font(.subheadline)
                            .foregroundStyle(.primary)
                        Spacer()
                        Text(statsSummary)
                            .font(.subheadline)
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .background(Color(uiColor: .secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    private var statsSummary: String {
        if config.showMaxHeartRate {
            return "\(config.effectiveHeartRate)/\(config.effectiveMaxHeartRate) bpm · \(config.effectiveCalories) cal"
        }
        return "\(config.effectiveHeartRate) bpm · \(config.effectiveCalories) cal"
    }

    // MARK: - Strength Optional Fields

    private var strengthDetailsSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionHeader("STRENGTH EXTRAS (OPTIONAL)")

            VStack(spacing: 0) {
                strengthTextRow(title: "Gym Name", placeholder: "e.g. Life Time", text: $config.gymName)
                Divider().padding(.leading, 16)
                strengthTextRow(title: "Sets", placeholder: "e.g. 18", text: $config.totalSets, keyboard: .numberPad)
                Divider().padding(.leading, 16)
                strengthTextRow(title: "Top Lift", placeholder: "e.g. Hip Thrust 185 lb × 8", text: $config.topLift)
                Divider().padding(.leading, 16)
                strengthTextRow(title: "PR", placeholder: "e.g. RDL 135 lb × 8", text: $config.prNote)
            }
            .background(Color(uiColor: .secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    private func strengthTextRow(
        title: String,
        placeholder: String,
        text: Binding<String>,
        keyboard: UIKeyboardType = .default
    ) -> some View {
        HStack(spacing: 12) {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.primary)
            Spacer(minLength: 8)
            TextField(placeholder, text: text)
                .font(.subheadline)
                .keyboardType(keyboard)
                .multilineTextAlignment(.trailing)
                .textInputAutocapitalization(.words)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
    }

    // MARK: - Style Controls

    private var styleSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionHeader("STYLE")

            VStack(spacing: 0) {
                HStack {
                    Text("Layout")
                        .font(.subheadline)
                    Spacer()
                    HStack(spacing: 6) {
                        ForEach(OverlayLayout.allCases) { layout in
                            Button {
                                withAnimation(.easeInOut(duration: 0.18)) {
                                    config.layout = layout
                                }
                            } label: {
                                Text(layout.label)
                                    .font(.caption.weight(.semibold))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 7)
                                    .background(config.layout == layout ? config.studio.accentColor : Color(uiColor: .tertiarySystemFill))
                                    .foregroundStyle(config.layout == layout ? .white : .primary)
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)

                Divider().padding(.leading, 16)

                VStack(alignment: .leading, spacing: 10) {
                    Text("Font")
                        .font(.subheadline)
                        .padding(.horizontal, 16)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(OverlayFontStyle.allCases) { style in
                                let isSelected = config.fontStyle == style
                                Button {
                                    withAnimation(.easeInOut(duration: 0.16)) {
                                        config.fontStyle = style
                                    }
                                } label: {
                                    Text(style.label)
                                        .font(style.font(size: 14, weight: .semibold))
                                        .padding(.horizontal, 13)
                                        .padding(.vertical, 7)
                                        .background(isSelected ? config.studio.accentColor : Color(uiColor: .tertiarySystemFill))
                                        .foregroundStyle(isSelected ? .white : .primary)
                                        .clipShape(Capsule())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                }
                .padding(.vertical, 12)

                Divider().padding(.leading, 16)

                HStack {
                    Text("Text Color")
                        .font(.subheadline)
                    Spacer()
                    HStack(spacing: 12) {
                        ForEach(OverlayColorScheme.allCases) { scheme in
                            Button {
                                config.colorScheme = scheme
                            } label: {
                                Circle()
                                    .fill(scheme == .studioAccent ? config.studio.accentColor : scheme.swatchColor)
                                    .frame(width: 28, height: 28)
                                    .overlay(
                                        Circle()
                                            .strokeBorder(Color.primary.opacity(0.25), lineWidth: 1)
                                    )
                                    .overlay(
                                        Circle()
                                            .strokeBorder(config.studio.accentColor, lineWidth: config.colorScheme == scheme ? 2.5 : 0)
                                            .padding(-4)
                                    )
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(scheme.label)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)

                Divider().padding(.leading, 16)

                Toggle("Subtle Drop Shadow", isOn: $config.showShadow)
                    .font(.subheadline)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)

                Divider().padding(.leading, 16)

                Toggle("Show Studio Logo / Label", isOn: $config.showWordmark)
                    .font(.subheadline)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)

                if config.showWordmark {
                    Divider().padding(.leading, 16)

                    HStack(spacing: 10) {
                        Text("Custom Logo")
                            .font(.subheadline)
                        Spacer()

                        if config.customLogo != nil {
                            Button("Remove") {
                                logoStore.clearLogo(for: config.studio)
                                config.customLogo = nil
                                showToast("Switched back to wordmark", isError: false)
                            }
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.red)
                        }

                        PhotosPicker(selection: $selectedLogoItem, matching: .images) {
                            Label(config.customLogo == nil ? "Upload PNG" : "Replace", systemImage: "photo.badge.plus")
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, 11)
                                .padding(.vertical, 6)
                                .background(config.studio.accentColor.opacity(0.14))
                                .foregroundStyle(config.studio.accentColor)
                                .clipShape(Capsule())
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)

                    if config.customLogo != nil {
                        Divider().padding(.leading, 16)

                        Toggle("Match Logo to Text Color", isOn: $config.tintCustomLogo)
                            .font(.subheadline)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                    }
                }

                Divider().padding(.leading, 16)

                Toggle("Show Max Heart Rate", isOn: $config.showMaxHeartRate)
                    .font(.subheadline)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)

                Divider().padding(.leading, 16)

                Toggle("Show Date", isOn: $config.showDate)
                    .font(.subheadline)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
            }
            .background(Color(uiColor: .secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    // MARK: - Sticky Export Bar

    private var exportActionBar: some View {
        HStack(spacing: 10) {
            Button {
                saveToPhotos()
            } label: {
                HStack(spacing: 8) {
                    if isSaving {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Image(systemName: "square.and.arrow.down")
                            .fontWeight(.semibold)
                    }
                    Text("Save PNG to Photos")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .tint(config.studio.accentColor)
            .disabled(isSaving)

            Button {
                copyToClipboard()
            } label: {
                Image(systemName: "doc.on.doc")
                    .font(.body.weight(.semibold))
                    .frame(width: 48, height: 48)
            }
            .buttonStyle(.bordered)
            .accessibilityLabel("Copy transparent PNG")

            Button {
                prepareShareSheet()
            } label: {
                Image(systemName: "square.and.arrow.up")
                    .font(.body.weight(.semibold))
                    .frame(width: 48, height: 48)
            }
            .buttonStyle(.bordered)
            .accessibilityLabel("Share transparent PNG")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
    }

    // MARK: - Actions

    private func recordCurrentSelections() {
        recents.recordFormat(config.effectiveClassFormat, for: config.studio)
        if config.studio.includesMuscleFocus && !config.effectiveMuscleFocus.isEmpty {
            recents.recordMuscleFocus(config.effectiveMuscleFocus, for: config.studio)
        }
    }

    private func saveToPhotos() {
        guard !isSaving else { return }
        isSaving = true
        recordCurrentSelections()

        guard let pngData = OverlayRenderer.renderPNGData(for: config) else {
            isSaving = false
            showToast("Could not render transparent PNG.", isError: true)
            return
        }

        Task {
            do {
                try await PhotoLibraryService.saveTransparentPNG(pngData)
                isSaving = false
                showToast("Saved transparent PNG to Photos", isError: false)
            } catch {
                isSaving = false
                showToast(error.localizedDescription, isError: true)
            }
        }
    }

    private func copyToClipboard() {
        recordCurrentSelections()
        guard let pngData = OverlayRenderer.renderPNGData(for: config) else {
            showToast("Could not render transparent PNG.", isError: true)
            return
        }
        PhotoLibraryService.copyTransparentPNG(pngData)
        showToast("Copied PNG — paste straight onto Stories", isError: false)
    }

    private func prepareShareSheet() {
        recordCurrentSelections()
        guard let pngData = OverlayRenderer.renderPNGData(for: config) else {
            showToast("Could not render transparent PNG.", isError: true)
            return
        }
        do {
            shareFileURL = try PhotoLibraryService.writeTempPNGFile(pngData, studio: config.studio)
            showShareSheet = true
        } catch {
            showToast("Could not prepare share file.", isError: true)
        }
    }

    private func showToast(_ message: String, isError: Bool) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
            toastMessage = message
            toastIsError = isError
        }
        Task {
            try? await Task.sleep(for: .seconds(2.6))
            withAnimation(.easeOut(duration: 0.25)) {
                if toastMessage == message {
                    toastMessage = nil
                }
            }
        }
    }

    // MARK: - Helpers

    private func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .tracking(0.8)
            .foregroundStyle(.secondary)
            .padding(.horizontal, 8)
            .padding(.bottom, 6)
    }

    private func detailRow(title: String, value: String, showChevron: Bool) -> some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.primary)
            Spacer(minLength: 12)
            Text(value)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
                .lineLimit(1)
            if showChevron {
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .contentShape(Rectangle())
    }

    private func toastBanner(message: String, isError: Bool) -> some View {
        HStack(spacing: 8) {
            Image(systemName: isError ? "exclamationmark.circle.fill" : "checkmark.circle.fill")
                .foregroundStyle(isError ? .red : .green)
            Text(message)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.primary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.regularMaterial)
        .clipShape(Capsule())
        .shadow(color: .black.opacity(0.15), radius: 10, y: 4)
        .padding(.horizontal, 20)
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
