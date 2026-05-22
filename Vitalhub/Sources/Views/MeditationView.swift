import SwiftUI

struct MeditationView: View {
    @Environment(\.dismiss) var dismiss
    @State private var timeRemaining: Int = 60 // Default to 1 minute
    @State private var isActive: Bool = false
    @State private var isBreathingIn: Bool = false
    @State private var sessionStartDate: Date?
    @State private var selectedDuration: Int = 60 // 1 minute

    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    let durations = [
        ("1 Min", 60),
        ("5 Min", 300),
        ("10 Min", 600)
    ]

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            VStack(spacing: 40) {
                // Header
                HStack {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.gray)
                    }
                    Spacer()
                    Text("Mindfulness")
                        .font(.title2)
                        .fontWeight(.bold)
                    Spacer()
                    // Invisible placeholder for symmetry
                    Image(systemName: "xmark.circle.fill")
                        .font(.title)
                        .foregroundColor(.clear)
                }
                .padding()

                if !isActive && sessionStartDate == nil {
                    // Duration Picker
                    HStack(spacing: 15) {
                        ForEach(durations, id: \.1) { label, seconds in
                            Button(action: {
                                selectedDuration = seconds
                                timeRemaining = seconds
                            }) {
                                Text(label)
                                    .font(.headline)
                                    .padding(.vertical, 10)
                                    .padding(.horizontal, 20)
                                    .background(selectedDuration == seconds ? Theme.accent : Color.gray.opacity(0.2))
                                    .foregroundColor(selectedDuration == seconds ? .white : .primary)
                                    .cornerRadius(20)
                            }
                        }
                    }
                    .padding(.top, 20)
                }

                Spacer()

                // Breathing Animation
                ZStack {
                    Circle()
                        .fill(Theme.accent.opacity(0.3))
                        .frame(width: 250, height: 250)
                        .scaleEffect(isBreathingIn ? 1.2 : 0.8)

                    Circle()
                        .fill(Theme.accent.opacity(0.6))
                        .frame(width: 200, height: 200)
                        .scaleEffect(isBreathingIn ? 1.1 : 0.9)

                    Circle()
                        .fill(Theme.accent)
                        .frame(width: 150, height: 150)

                    Text(isActive ? (isBreathingIn ? "Breathe In" : "Breathe Out") : "Ready")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }
                .animation(isActive ? .easeInOut(duration: 4) : .easeOut(duration: 1), value: isBreathingIn)

                Spacer()

                // Timer Text
                Text(timeString(time: timeRemaining))
                    .font(.system(size: 60, weight: .thin, design: .rounded))

                // Start / Stop Button
                Button(action: {
                    if isActive {
                        stopSession(completed: false)
                    } else {
                        startSession()
                    }
                }) {
                    Text(isActive ? "Stop" : "Start Session")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(isActive ? Color.red : Theme.accent)
                        .cornerRadius(15)
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 40)
            }
        }
        .onReceive(timer) { _ in
            guard isActive else { return }

            if timeRemaining > 0 {
                timeRemaining -= 1

                // Toggle breathing every 4 seconds
                if timeRemaining % 4 == 0 {
                    isBreathingIn.toggle()
                    // Haptic feedback could be triggered here via HapticsManager or native API
                    let generator = UIImpactFeedbackGenerator(style: .light)
                    generator.impactOccurred()
                }
            } else {
                stopSession(completed: true)
            }
        }
    }

    private func startSession() {
        sessionStartDate = Date()
        isActive = true
        isBreathingIn = true
    }

    private func stopSession(completed: Bool) {
        isActive = false
        isBreathingIn = false

        if completed, let start = sessionStartDate {
            let end = Date()
            HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: end) { success, error in
                if success {
                    print("Mindful session saved successfully.")
                } else if let error = error {
                    print("Failed to save mindful session: \(error.localizedDescription)")
                }

                // Trigger success haptic
                let generator = UINotificationFeedbackGenerator()
                generator.notificationOccurred(.success)

                dismiss()
            }
        } else {
            // Cancelled
            sessionStartDate = nil
            timeRemaining = selectedDuration
        }
    }

    private func timeString(time: Int) -> String {
        let minutes = time / 60
        let seconds = time % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

struct MeditationView_Previews: PreviewProvider {
    static var previews: some View {
        MeditationView()
    }
}
