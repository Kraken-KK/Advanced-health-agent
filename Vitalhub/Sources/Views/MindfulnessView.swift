import SwiftUI
import HealthKit

struct MindfulnessView: View {
    @Environment(\.dismiss) var dismiss

    // Session State
    @State private var isSessionActive = false
    @State private var sessionStartDate: Date? = nil
    @State private var accumulatedTime: TimeInterval = 0
    @State private var displayDuration: TimeInterval = 0

    // Animation State
    @State private var breathScale: CGFloat = 1.0
    @State private var isBreathingIn = false

    // Timers
    @State private var timer: Timer? = nil
    @State private var animationTimer: Timer? = nil

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack(spacing: 40) {
                // Header
                HStack {
                    Button(action: endSessionAndDismiss) {
                        Image(systemName: "xmark")
                            .font(.title2)
                            .foregroundColor(.primary)
                            .padding()
                            .background(Color.gray.opacity(0.2))
                            .clipShape(Circle())
                    }
                    Spacer()
                }
                .padding()

                Spacer()

                // Breathing Animation Container
                ZStack {
                    Circle()
                        .fill(Theme.accent.opacity(0.3))
                        .frame(width: 200, height: 200)
                        .scaleEffect(breathScale)
                        .animation(.easeInOut(duration: 4.0), value: breathScale)

                    Circle()
                        .fill(Theme.accent)
                        .frame(width: 100, height: 100)

                    Text(isSessionActive ? (isBreathingIn ? "Breathe In" : "Breathe Out") : "Ready")
                        .font(.headline)
                        .foregroundColor(.white)
                }

                Spacer()

                // Timer Display
                Text(timeString(from: displayDuration))
                    .font(.system(size: 60, weight: .thin, design: .rounded))
                    .padding()
                    .glassEffect()

                // Controls
                Button(action: toggleSession) {
                    Text(isSessionActive ? "Pause" : (accumulatedTime == 0 ? "Start" : "Resume"))
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .frame(width: 200, height: 60)
                        .background(Theme.accent)
                        .cornerRadius(30)
                        .shadow(color: Theme.accent.opacity(0.5), radius: 10, x: 0, y: 5)
                }
                .padding(.bottom, 50)
            }
        }
        .onDisappear {
            cleanupSession()
        }
    }

    private func toggleSession() {
        if isSessionActive {
            pauseSession()
        } else {
            resumeSession()
        }
    }

    private func resumeSession() {
        isSessionActive = true
        sessionStartDate = Date()

        // Start duration timer
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            if let start = sessionStartDate {
                displayDuration = accumulatedTime + Date().timeIntervalSince(start)
            }
        }

        // Start breathing animation
        startBreathingAnimation()
    }

    private func pauseSession() {
        isSessionActive = false

        // Stop duration timer and accumulate time
        if let start = sessionStartDate {
            accumulatedTime += Date().timeIntervalSince(start)
        }
        sessionStartDate = nil
        timer?.invalidate()
        timer = nil

        // Stop breathing animation and reset baseline
        animationTimer?.invalidate()
        animationTimer = nil
        breathScale = 1.0
        isBreathingIn = false
    }

    private func startBreathingAnimation() {
        // Initial breath in
        isBreathingIn = true
        breathScale = 1.5

        animationTimer = Timer.scheduledTimer(withTimeInterval: 4.0, repeats: true) { _ in
            isBreathingIn.toggle()
            breathScale = isBreathingIn ? 1.5 : 1.0
        }
    }

    private func endSessionAndDismiss() {
        pauseSession()

        if accumulatedTime > 0 {
            let endDate = Date()
            let startDate = endDate.addingTimeInterval(-accumulatedTime)

            HealthKitManager.shared.saveMindfulSession(startDate: startDate, endDate: endDate) { success, error in
                if !success, let error = error {
                    print("Error saving mindful session: \(error.localizedDescription)")
                }
            }
        }

        dismiss()
    }

    private func cleanupSession() {
        timer?.invalidate()
        animationTimer?.invalidate()
        isSessionActive = false
    }

    private func timeString(from interval: TimeInterval) -> String {
        let minutes = Int(interval) / 60
        let seconds = Int(interval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
