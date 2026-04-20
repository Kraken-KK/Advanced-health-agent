import SwiftUI

struct MindfulnessView: View {
    @State private var isMeditating = false
    @State private var timeRemaining: Int = 300 // Default 5 mins
    @State private var selectedDuration: Int = 300
    @State private var scale: CGFloat = 1.0
    @State private var breathingOpacity: Double = 0.5
    @State private var timer: Timer? = nil
    @State private var sessionStartDate: Date? = nil

    // Instruction state based on elapsed time mapping to a 8-second breathing cycle
    @State private var instructionText: String = "Ready to start"

    let durations = [
        (60, "1 Min"),
        (180, "3 Mins"),
        (300, "5 Mins"),
        (600, "10 Mins")
    ]

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack(spacing: 40) {
                // Header
                Text("Mindfulness")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(.top, 40)

                // Breathing Animation Circle
                ZStack {
                    Circle()
                        .fill(Theme.accent.opacity(0.2))
                        .frame(width: 250, height: 250)
                        .scaleEffect(scale)

                    Circle()
                        .fill(Theme.accent.opacity(0.4))
                        .frame(width: 200, height: 200)
                        .scaleEffect(scale)

                    Circle()
                        .fill(Theme.accent.opacity(breathingOpacity))
                        .frame(width: 150, height: 150)
                        .scaleEffect(scale)

                    VStack {
                        Text(instructionText)
                            .font(.title2)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                            .animation(.easeInOut, value: instructionText)

                        if isMeditating {
                            Text(timeString(from: timeRemaining))
                                .font(.system(size: 40, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                                .padding(.top, 5)
                        }
                    }
                }
                .frame(height: 300)

                // Controls
                VStack(spacing: 30) {
                    if !isMeditating {
                        // Duration Picker
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Select Duration")
                                .font(.headline)
                                .foregroundColor(.gray)

                            HStack(spacing: 15) {
                                ForEach(durations, id: \.0) { duration in
                                    Button(action: {
                                        selectedDuration = duration.0
                                        timeRemaining = duration.0
                                    }) {
                                        Text(duration.1)
                                            .font(.subheadline)
                                            .fontWeight(.medium)
                                            .padding(.vertical, 10)
                                            .padding(.horizontal, 15)
                                            .background(selectedDuration == duration.0 ? Theme.accent : Color.white.opacity(0.1))
                                            .foregroundColor(.white)
                                            .cornerRadius(20)
                                    }
                                }
                            }
                        }
                        .padding()
                        .modifier(GlassModifier())
                    }

                    // Start/Stop Button
                    Button(action: {
                        if isMeditating {
                            stopMeditation()
                        } else {
                            startMeditation()
                        }
                    }) {
                        Text(isMeditating ? "End Session" : "Start Session")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(isMeditating ? Color.red.opacity(0.8) : Theme.accent)
                            .cornerRadius(Theme.cornerRadius)
                    }
                    .padding(.horizontal, 40)
                }

                Spacer()
            }
        }
        .onDisappear {
            stopMeditation() // Ensure timer is invalidated when view is dismissed
        }
    }

    private func startMeditation() {
        isMeditating = true
        sessionStartDate = Date()
        timeRemaining = selectedDuration

        // Start Timer
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            guard let startDate = sessionStartDate else { return }

            let elapsed = Int(Date().timeIntervalSince(startDate))
            let remaining = selectedDuration - elapsed

            if remaining <= 0 {
                completeMeditation()
            } else {
                timeRemaining = remaining
                updateBreathingCycle(elapsedTime: elapsed)
            }
        }

        // Initial Breathing State
        updateBreathingCycle(elapsedTime: 0)
    }

    private func stopMeditation() {
        timer?.invalidate()
        timer = nil
        isMeditating = false
        instructionText = "Ready to start"

        // Reset animation states
        withAnimation(.easeInOut(duration: 1.0)) {
            scale = 1.0
            breathingOpacity = 0.5
        }
    }

    private func completeMeditation() {
        stopMeditation()

        // Save to HealthKit
        if let startDate = sessionStartDate {
            HealthKitManager.shared.saveMindfulSession(startDate: startDate, endDate: Date()) { success, error in
                if success {
                    HapticsManager.shared.notification(type: .success)
                } else if let error = error {
                    print("Failed to save mindful session: \(error.localizedDescription)")
                }
            }
        }

        instructionText = "Session Complete"
    }

    // Updates UI elements based on an 8-second breathing cycle
    // Inhale: 4 seconds, Exhale: 4 seconds
    private func updateBreathingCycle(elapsedTime: Int) {
        let cycleTime = elapsedTime % 8

        if cycleTime < 4 {
            instructionText = "Breathe In"
            withAnimation(.easeInOut(duration: 4.0)) {
                scale = 1.5
                breathingOpacity = 0.8
            }
        } else {
            instructionText = "Breathe Out"
            withAnimation(.easeInOut(duration: 4.0)) {
                scale = 1.0
                breathingOpacity = 0.3
            }
        }
    }

    private func timeString(from seconds: Int) -> String {
        let minutes = seconds / 60
        let secs = seconds % 60
        return String(format: "%02d:%02d", minutes, secs)
    }
}
