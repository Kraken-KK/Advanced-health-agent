import SwiftUI

struct SleepTrackerView: View {
    @ObservedObject var healthKitManager = HealthKitManager.shared

    @State private var sleepStart = Calendar.current.date(byAdding: .hour, value: -8, to: Date()) ?? Date()
    @State private var sleepEnd = Date()
    @State private var isSaving = false
    @State private var showSuccessMessage = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                HStack {
                    Text("Sleep Tracker")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    Spacer()
                    Image(systemName: "moon.stars.fill")
                        .font(.largeTitle)
                        .foregroundColor(.indigo)
                }
                .padding(.horizontal)
                .padding(.top)

                // Current Sleep Stats Card
                VStack(alignment: .leading, spacing: 10) {
                    Text("Last Night's Sleep")
                        .font(.headline)
                        .foregroundColor(.secondary)

                    HStack {
                        Image(systemName: "bed.double.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.indigo)

                        Spacer()

                        VStack(alignment: .trailing) {
                            Text(String(format: "%.1f", healthKitManager.sleepDuration))
                                .font(.system(size: 48, weight: .bold))
                            Text("Hours")
                                .font(.title3)
                                .foregroundColor(.secondary)
                        }
                    }

                    ProgressView(value: min(healthKitManager.sleepDuration / 8.0, 1.0))
                        .tint(.indigo)
                        .padding(.top, 5)

                    Text("Goal: 8.0 Hours")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
                .glassEffect()
                .padding(.horizontal)

                // Manual Entry Form
                VStack(alignment: .leading, spacing: 15) {
                    Text("Log Sleep")
                        .font(.title2)
                        .fontWeight(.bold)
                        .padding(.bottom, 5)

                    DatePicker("Fell Asleep", selection: $sleepStart, displayedComponents: [.date, .hourAndMinute])
                        .datePickerStyle(.compact)
                        .accentColor(.indigo)

                    Divider()
                        .background(Color.white.opacity(0.2))

                    DatePicker("Woke Up", selection: $sleepEnd, displayedComponents: [.date, .hourAndMinute])
                        .datePickerStyle(.compact)
                        .accentColor(.indigo)

                    Button(action: saveSleepData) {
                        HStack {
                            if isSaving {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Image(systemName: "checkmark.circle.fill")
                                Text("Save Sleep")
                            }
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(gradient: Gradient(colors: [Color.indigo, Color.purple]), startPoint: .leading, endPoint: .trailing)
                        )
                        .cornerRadius(15)
                    }
                    .padding(.top, 10)
                    .disabled(isSaving || sleepStart >= sleepEnd)
                    .opacity((isSaving || sleepStart >= sleepEnd) ? 0.6 : 1.0)

                    if showSuccessMessage {
                        Text("Sleep saved successfully!")
                            .foregroundColor(.green)
                            .font(.callout)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.top, 5)
                            .transition(.opacity)
                    }
                }
                .padding()
                .glassEffect()
                .padding(.horizontal)

                Spacer(minLength: 100) // Floating chat button spacing
            }
        }
        .background(Theme.background)
        .onAppear {
            healthKitManager.fetchHealthData()
        }
    }

    private func saveSleepData() {
        guard sleepStart < sleepEnd else { return }

        isSaving = true
        showSuccessMessage = false

        healthKitManager.saveSleepAnalysis(startDate: sleepStart, endDate: sleepEnd) { success, error in
            isSaving = false

            if success {
                withAnimation {
                    showSuccessMessage = true
                }

                // Hide success message after 3 seconds
                DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                    withAnimation {
                        showSuccessMessage = false
                    }
                }

                // Provide haptic feedback
                HapticsManager.shared.notification(type: .success)
            } else {
                HapticsManager.shared.notification(type: .error)
            }
        }
    }
}
