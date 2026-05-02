import SwiftUI
import HealthKit

struct MindfulnessView: View {
    @ObservedObject var healthKitManager = HealthKitManager.shared

    @State private var isBreathing = false
    @State private var sessionTimer: Timer?
    @State private var elapsedTime: TimeInterval = 0
    @State private var isSessionActive = false
    @State private var sessionStartDate: Date?

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack(spacing: 40) {
                Text("Mindfulness")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(Theme.primary)
                    .padding(.top, 40)

                Text("Today: \(healthKitManager.mindfulMinutes) min")
                    .font(.headline)
                    .foregroundColor(Theme.accent)

                Spacer()

                // Breathing Animation Circle
                ZStack {
                    Circle()
                        .fill(Theme.glassGradient)
                        .frame(width: 200, height: 200)
                        .scaleEffect(isBreathing ? 1.5 : 1.0)
                        .animation(
                            isSessionActive ? Animation.easeInOut(duration: 4.0).repeatForever(autoreverses: true) : .default,
                            value: isBreathing
                        )
                        .modifier(GlassModifier())

                    Text(isSessionActive ? timeString(time: elapsedTime) : "Breathe")
                        .font(.title)
                        .fontWeight(.medium)
                        .foregroundColor(Theme.primary)
                }

                Spacer()

                Button(action: {
                    toggleSession()
                }) {
                    Text(isSessionActive ? "End Session" : "Start Session")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Theme.accent)
                        .cornerRadius(Theme.cornerRadius)
                }
                .padding(.horizontal, Theme.padding)
                .padding(.bottom, 80) // To account for tab bar
            }
        }
        .onDisappear {
            stopSession()
        }
    }

    private func toggleSession() {
        if isSessionActive {
            stopSession()

            // Save the session to HealthKit
            if elapsedTime > 0 {
                healthKitManager.saveMindfulSession(duration: elapsedTime) { success, error in
                    if success {
                        print("Mindful session saved successfully")
                    } else if let error = error {
                        print("Error saving mindful session: \(error.localizedDescription)")
                    }
                }
            }
        } else {
            startSession()
        }
    }

    private func startSession() {
        isSessionActive = true
        elapsedTime = 0
        sessionStartDate = Date()
        isBreathing = true

        sessionTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if let startDate = sessionStartDate {
                elapsedTime = Date().timeIntervalSince(startDate)
            }
        }
    }

    private func stopSession() {
        isSessionActive = false
        isBreathing = false
        sessionTimer?.invalidate()
        sessionTimer = nil
        sessionStartDate = nil
    }

    private func timeString(time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

struct MindfulnessView_Previews: PreviewProvider {
    static var previews: some View {
        MindfulnessView()
    }
}
