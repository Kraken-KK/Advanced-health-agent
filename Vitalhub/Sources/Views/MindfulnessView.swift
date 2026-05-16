import SwiftUI

struct MindfulnessView: View {
    @Environment(\.dismiss) var dismiss

    @State private var isActive = false
    @State private var timeRemaining = 60 // 1 minute session
    @State private var isBreathingIn = false
    @State private var scale: CGFloat = 1.0
    @State private var sessionTimer: Timer?
    @State private var startDate: Date?

    let totalDuration = 60

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            VStack {
                HStack {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Text("Mindfulness")
                        .font(.headline)
                    Spacer()
                    // Invisible spacer for balance
                    Image(systemName: "xmark.circle.fill")
                        .font(.title)
                        .foregroundColor(.clear)
                }
                .padding()

                Spacer()

                ZStack {
                    // Outer rings
                    Circle()
                        .stroke(Color.purple.opacity(0.3), lineWidth: 2)
                        .frame(width: 280, height: 280)
                        .scaleEffect(isActive ? (isBreathingIn ? 1.2 : 0.8) : 1.0)

                    Circle()
                        .stroke(Color.purple.opacity(0.5), lineWidth: 4)
                        .frame(width: 240, height: 240)
                        .scaleEffect(isActive ? (isBreathingIn ? 1.1 : 0.9) : 1.0)

                    // Core circle
                    Circle()
                        .fill(LinearGradient(gradient: Gradient(colors: [.purple, .blue]), startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 200, height: 200)
                        .scaleEffect(isActive ? (isBreathingIn ? 1.1 : 0.9) : 1.0)
                        .shadow(color: .purple.opacity(0.5), radius: 20, x: 0, y: 10)

                    VStack {
                        Text(isActive ? (isBreathingIn ? "Breathe In" : "Breathe Out") : "Ready?")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)

                        if isActive {
                            Text("\(timeRemaining)")
                                .font(.system(size: 40, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                        }
                    }
                }
                .animation(isActive ? .easeInOut(duration: 4.0).repeatForever(autoreverses: true) : .easeOut(duration: 1.0), value: isBreathingIn)
                .animation(.easeOut(duration: 1.0), value: isActive)

                Spacer()

                Button(action: {
                    toggleSession()
                }) {
                    Text(isActive ? "Stop" : "Start Session")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(isActive ? Color.red : Color.purple)
                        .cornerRadius(15)
                }
                .padding()
            }
        }
        .onDisappear {
            stopSession()
        }
    }

    private func toggleSession() {
        if isActive {
            stopSession()
        } else {
            startSession()
        }
    }

    private func startSession() {
        isActive = true
        startDate = Date()
        timeRemaining = totalDuration

        // Start breathing animation
        isBreathingIn = true

        // Setup timer
        sessionTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if timeRemaining > 0 {
                timeRemaining -= 1

                // Toggle breathing text/direction every 4 seconds
                if (totalDuration - timeRemaining) % 4 == 0 {
                    isBreathingIn.toggle()
                }
            } else {
                finishSession()
            }
        }
    }

    private func stopSession() {
        isActive = false
        isBreathingIn = false
        sessionTimer?.invalidate()
        sessionTimer = nil
    }

    private func finishSession() {
        stopSession()

        if let start = startDate {
            let end = Date()
            HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: end) { success, error in
                if success {
                    print("Mindful session saved to HealthKit.")
                } else if let error = error {
                    print("Error saving mindful session: \(error.localizedDescription)")
                }
            }
        }

        // Optional: Trigger a success haptic or alert
        // HapticsManager.shared.notification(type: .success)

        dismiss()
    }
}
