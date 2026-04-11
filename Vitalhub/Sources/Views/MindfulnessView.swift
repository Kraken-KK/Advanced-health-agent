import SwiftUI

struct MindfulnessView: View {
    @State private var isBreathing = false
    @State private var sessionTimeRemaining = 60
    @State private var isSessionActive = false
    @State private var sessionTimer: Timer?
    @State private var breathingText = "Tap to Begin"

    // 4-7-8 Breathing Cycle
    let inhaleDuration = 4.0
    let holdDuration = 7.0
    let exhaleDuration = 8.0

    var body: some View {
        ZStack {
            Theme.background
                .ignoresSafeArea()

            VStack(spacing: 40) {
                Text("Mindfulness")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(.top)

                Spacer()

                // Breathing Circle Animation
                ZStack {
                    Circle()
                        .fill(Theme.glassGradient)
                        .frame(width: 200, height: 200)
                        .scaleEffect(isBreathing ? 1.5 : 1.0)
                        .animation(isSessionActive ? .easeInOut(duration: inhaleDuration) : .default, value: isBreathing)
                        .glassEffect(cornerRadius: 100)

                    Circle()
                        .stroke(Color.white.opacity(0.3), lineWidth: 2)
                        .frame(width: 200, height: 200)
                        .scaleEffect(isBreathing ? 1.5 : 1.0)
                        .animation(isSessionActive ? .easeInOut(duration: inhaleDuration) : .default, value: isBreathing)

                    Text(breathingText)
                        .font(.title2)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                }
                .onTapGesture {
                    if !isSessionActive {
                        startSession()
                    } else {
                        stopSession()
                    }
                }

                Spacer()

                // Session Timer
                if isSessionActive {
                    Text("\(sessionTimeRemaining)s")
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.white.opacity(0.1))
                        .clipShape(Capsule())
                        .glassEffect(cornerRadius: 30)
                }

                Spacer()
            }
        }
        .sensoryFeedback(.impact(weight: .heavy), trigger: isBreathing)
        .onDisappear {
            stopSession()
        }
    }

    private func startSession() {
        isSessionActive = true
        sessionTimeRemaining = 60
        startBreathingCycle()

        sessionTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if sessionTimeRemaining > 0 {
                sessionTimeRemaining -= 1
            } else {
                completeSession()
            }
        }
    }

    private func stopSession() {
        isSessionActive = false
        sessionTimer?.invalidate()
        sessionTimer = nil
        isBreathing = false
        breathingText = "Tap to Begin"
    }

    private func completeSession() {
        stopSession()
        breathingText = "Session\nComplete"

        // Log to HealthKit
        let endDate = Date()
        let startDate = Calendar.current.date(byAdding: .minute, value: -1, to: endDate) ?? endDate
        HealthKitManager.shared.saveMindfulSession(startDate: startDate, endDate: endDate) { success, error in
            if success {
                print("Mindful session saved successfully.")
            } else if let error = error {
                print("Error saving mindful session: \(error.localizedDescription)")
            }
        }
    }

    private func startBreathingCycle() {
        guard isSessionActive else { return }

        // Inhale
        breathingText = "Breathe In"
        isBreathing = true

        // Hold
        DispatchQueue.main.asyncAfter(deadline: .now() + inhaleDuration) {
            guard isSessionActive else { return }
            breathingText = "Hold"

            // Exhale
            DispatchQueue.main.asyncAfter(deadline: .now() + holdDuration) {
                guard isSessionActive else { return }
                breathingText = "Breathe Out"
                isBreathing = false // Shrink circle

                // Loop
                DispatchQueue.main.asyncAfter(deadline: .now() + exhaleDuration) {
                    startBreathingCycle()
                }
            }
        }
    }
}
