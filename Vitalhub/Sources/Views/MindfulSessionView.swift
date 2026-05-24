import SwiftUI

struct MindfulSessionView: View {
    @Environment(\.dismiss) var dismiss

    @State private var isActive = false
    @State private var isBreathingIn = true
    @State private var sessionDuration: TimeInterval = 0
    @State private var startDate: Date?
    @State private var timer: Timer?
    @State private var animationScale: CGFloat = 1.0

    private let breathDuration: TimeInterval = 4.0

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack {
                // Header
                HStack {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .font(.title2)
                            .foregroundColor(.white)
                            .padding()
                            .background(Circle().fill(Color.white.opacity(0.2)))
                    }
                    Spacer()
                }
                .padding()

                Spacer()

                // Breathing Animation
                ZStack {
                    Circle()
                        .fill(Theme.accent.opacity(0.3))
                        .frame(width: 250, height: 250)
                        .scaleEffect(animationScale)
                        .animation(isActive ? .easeInOut(duration: breathDuration).repeatForever(autoreverses: true) : .easeOut(duration: 1.0), value: animationScale)

                    Circle()
                        .fill(Theme.accent.opacity(0.6))
                        .frame(width: 150, height: 150)
                        .scaleEffect(animationScale)
                        .animation(isActive ? .easeInOut(duration: breathDuration).repeatForever(autoreverses: true) : .easeOut(duration: 1.0), value: animationScale)

                    Text(isActive ? (isBreathingIn ? "Breathe In" : "Breathe Out") : "Ready?")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .animation(.easeInOut, value: isBreathingIn)
                }

                Spacer()

                // Session Stats
                if sessionDuration > 0 && !isActive {
                    Text("Session Length: \(formatTime(sessionDuration))")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.bottom, 20)
                }

                // Control Button
                Button(action: toggleSession) {
                    Text(isActive ? "Stop" : (sessionDuration > 0 ? "Start Again" : "Start"))
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(isActive ? Color.red : Theme.accent)
                        .cornerRadius(Theme.cornerRadius)
                }
                .padding(.horizontal, Theme.padding)
                .padding(.bottom, Theme.padding * 2)
            }
        }
        .onDisappear {
            cleanupSession()
        }
    }

    private func cleanupSession() {
        if isActive {
            isActive = false
            timer?.invalidate()
            timer = nil

            if let start = startDate {
                let end = Date()
                let duration = end.timeIntervalSince(start)
                sessionDuration += duration

                // Save to HealthKit
                HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: end) { success, error in
                    if let error = error {
                        print("Failed to save mindful session: \(error.localizedDescription)")
                    } else if success {
                        print("Successfully saved mindful session")
                    }
                }
            }
            startDate = nil
        }
    }

    private func toggleSession() {
        if isActive {
            // Stop Session
            cleanupSession()
            animationScale = 1.0

            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()

        } else {
            // Start Session
            isActive = true
            startDate = Date()
            sessionDuration = 0
            isBreathingIn = true

            // Trigger haptic
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.impactOccurred()

            // Start breathing cycle
            animationScale = 1.5

            timer = Timer.scheduledTimer(withTimeInterval: breathDuration, repeats: true) { _ in
                isBreathingIn.toggle()
                let feedbackGenerator = UIImpactFeedbackGenerator(style: .soft)
                feedbackGenerator.impactOccurred()
            }
        }
    }

    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
