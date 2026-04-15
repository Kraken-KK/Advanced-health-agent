import SwiftUI

struct MindfulnessView: View {
    @Environment(\.dismiss) var dismiss

    @State private var isBreathingIn = false
    @State private var timeRemaining = 60 // 1 minute default
    @State private var isActive = false
    @State private var sessionStartDate: Date? = nil
    @State private var timer: Timer? = nil

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            VStack {
                HStack {
                    Spacer()
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.white.opacity(0.6))
                    }
                    .padding()
                }

                Spacer()

                Text(isActive ? (isBreathingIn ? "Breathe In" : "Breathe Out") : "Ready to relax?")
                    .font(.title)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                    .animation(.easeInOut, value: isBreathingIn)

                ZStack {
                    // Outer glow
                    Circle()
                        .fill(Theme.accent.opacity(0.2))
                        .frame(width: 250, height: 250)
                        .scaleEffect(isBreathingIn ? 1.2 : 0.8)
                        .blur(radius: 20)
                        .animation(.easeInOut(duration: 4).repeatForever(autoreverses: true), value: isBreathingIn)

                    // Inner liquid glass circle
                    Circle()
                        .fill(Theme.glassGradient)
                        .frame(width: 200, height: 200)
                        .scaleEffect(isBreathingIn ? 1.1 : 0.9)
                        .glassEffect(cornerRadius: 100, opacity: 0.8)
                        .animation(.easeInOut(duration: 4).repeatForever(autoreverses: true), value: isBreathingIn)
                        .overlay(
                            Text(timeString(timeRemaining))
                                .font(.system(size: 40, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                        )
                }
                .padding(.vertical, 50)

                Spacer()

                if !isActive {
                    HStack(spacing: 20) {
                        Button(action: { timeRemaining = 60 }) {
                            Text("1 Min")
                                .padding()
                                .background(timeRemaining == 60 ? Theme.accent.opacity(0.8) : Color.white.opacity(0.1))
                                .cornerRadius(15)
                                .foregroundColor(.white)
                        }
                        Button(action: { timeRemaining = 300 }) {
                            Text("5 Min")
                                .padding()
                                .background(timeRemaining == 300 ? Theme.accent.opacity(0.8) : Color.white.opacity(0.1))
                                .cornerRadius(15)
                                .foregroundColor(.white)
                        }
                    }
                    .padding(.bottom, 20)
                }

                Button(action: {
                    if isActive {
                        stopSession()
                    } else {
                        startSession()
                    }
                }) {
                    Text(isActive ? "End Session" : "Start Session")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Theme.accent)
                        .cornerRadius(15)
                        .shadow(color: Theme.accent.opacity(0.3), radius: 10, x: 0, y: 5)
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 40)
            }
        }
        .onDisappear {
            timer?.invalidate()
        }
        .sensoryFeedback(.impact(weight: .light), trigger: isBreathingIn)
    }

    private func startSession() {
        isActive = true
        sessionStartDate = Date()
        isBreathingIn = true

        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if timeRemaining > 0 {
                timeRemaining -= 1

                // Toggle breathing phase every 4 seconds
                if timeRemaining % 4 == 0 {
                    isBreathingIn.toggle()
                }
            } else {
                completeSession()
            }
        }
    }

    private func stopSession() {
        timer?.invalidate()
        isActive = false
        isBreathingIn = false
        timeRemaining = 60 // reset to default
        sessionStartDate = nil
    }

    private func completeSession() {
        timer?.invalidate()
        isActive = false
        isBreathingIn = false

        if let start = sessionStartDate {
            HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: Date()) { success, error in
                if success {
                    print("Mindful session saved successfully")
                } else if let error = error {
                    print("Failed to save mindful session: \(error.localizedDescription)")
                }
            }
        }

        // Haptic success
        if #available(iOS 17.0, *) {
            // Using sensory feedback modifier already
        } else {
            HapticsManager.shared.notification(type: .success)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            dismiss()
        }
    }

    private func timeString(_ seconds: Int) -> String {
        let minutes = seconds / 60
        let remainingSeconds = seconds % 60
        return String(format: "%d:%02d", minutes, remainingSeconds)
    }
}
