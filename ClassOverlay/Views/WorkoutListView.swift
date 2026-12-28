import SwiftUI

struct WorkoutListView: View {
    @ObservedObject var healthKit: HealthKitService
    let onSelectWorkout: (WorkoutRecord) -> Void

    var body: some View {
        List {
            if !healthKit.hasRequestedAuthorization || healthKit.workouts.isEmpty {
                Section {
                    connectionCard
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }

            if let errorMessage = healthKit.errorMessage {
                Section {
                    Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                        .font(.footnote)
                        .foregroundStyle(.orange)
                }
            }

            if !healthKit.workouts.isEmpty {
                Section {
                    ForEach(healthKit.workouts) { workout in
                        Button {
                            onSelectWorkout(workout)
                        } label: {
                            WorkoutRowView(workout: workout)
                        }
                        .buttonStyle(.plain)
                    }
                } header: {
                    HStack {
                        Text(healthKit.isShowingSampleData ? "Sample Workouts" : "Apple Watch Workouts")
                        Spacer()
                        if healthKit.isShowingSampleData {
                            Button("Connect Health") {
                                Task { await healthKit.requestAuthorizationAndLoad() }
                            }
                            .font(.caption.weight(.semibold))
                            .textCase(.none)
                        }
                    }
                }
            }

            Section {
                Button {
                    onSelectWorkout(WorkoutRecord.manualBlank())
                } label: {
                    Label("Create Manual Overlay", systemImage: "plus.circle.fill")
                        .fontWeight(.medium)
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("ClassStats")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if healthKit.isLoading {
                    ProgressView()
                } else {
                    Button {
                        Task {
                            if healthKit.hasRequestedAuthorization {
                                await healthKit.fetchRecentWorkouts()
                            } else {
                                await healthKit.requestAuthorizationAndLoad()
                            }
                        }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .accessibilityLabel("Refresh workouts")
                }
            }
        }
        .refreshable {
            if healthKit.hasRequestedAuthorization {
                await healthKit.fetchRecentWorkouts()
            } else {
                await healthKit.requestAuthorizationAndLoad()
            }
        }
    }

    private var connectionCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color.solidcoreBlue.opacity(0.15))
                        .frame(width: 48, height: 48)
                    Image(systemName: "applewatch.watchface")
                        .font(.title2)
                        .foregroundStyle(.solidcoreBlue)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("Apple Watch Workouts")
                        .font(.headline)
                    Text("Pull average heart rate, calories burned, and class timing directly from Apple Health.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            HStack(spacing: 10) {
                Button {
                    Task { await healthKit.requestAuthorizationAndLoad() }
                } label: {
                    Text(healthKit.hasRequestedAuthorization ? "Refresh Health Data" : "Connect Apple Health")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                }
                .buttonStyle(.borderedProminent)
                .tint(.solidcoreBlue)

                Button {
                    healthKit.loadSampleWorkouts()
                } label: {
                    Text("Try Samples")
                        .font(.subheadline.weight(.semibold))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                }
                .buttonStyle(.bordered)
            }

            if healthKit.hasRequestedAuthorization && healthKit.workouts.isEmpty && !healthKit.isLoading {
                Text("No workouts found yet. Record a workout on Apple Watch, or tap \"Try Samples\" to preview overlays.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(18)
        .background(Color(uiColor: .secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .padding(.vertical, 6)
    }
}
