import SwiftUI

struct ContentView: View {
    @StateObject private var healthKit = HealthKitService()
    @State private var selectedWorkout: WorkoutRecord?

    var body: some View {
        NavigationStack {
            WorkoutListView(healthKit: healthKit) { workout in
                selectedWorkout = workout
            }
            .navigationDestination(item: $selectedWorkout) { workout in
                OverlayEditorView(workout: workout)
            }
        }
    }
}
