import SwiftUI
import HealthKit

struct MindfulnessView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var isBreathing = false
    @State private var breathScale: CGFloat = 1.0
    @State private var sessionDuration = 60 // seconds
    @State private var timeRemaining = 60
    @State private var activeDuration: TimeInterval = 0
    @State private var timer: Timer?
    @State private var startDate: Date?

    let healthKitManager = HealthKitManager.shared

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            VStack(spacing: 40) {
                HStack {
                    Button(action: {
                        stopSession()
                        presentationMode.wrappedValue.dismiss()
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

                Text(timeString(from: timeRemaining))
                    .font(.system(size: 60, weight: .bold, design: .rounded))
                    .foregroundColor(.white)

                ZStack {
                    Circle()
                        .stroke(Theme.accent.opacity(0.3), lineWidth: 20)
                        .frame(width: 200, height: 200)

                    Circle()
                        .fill(Theme.accent)
                        .frame(width: 200, height: 200)
                        .scaleEffect(breathScale)
                        .animation(isBreathing ? .easeInOut(duration: 4.0) : .default, value: breathScale)
                }

                Text(isBreathing ? (breathScale > 1.0 ? "Breathe In..." : "Breathe Out...") : "Ready to relax?")
                    .font(.title2)
                    .foregroundColor(.white)
                    .animation(nil, value: breathScale) // prevent text from animating size

                Spacer()

                Button(action: {
                    toggleSession()
                }) {
                    Text(isBreathing ? "Pause" : (activeDuration > 0 ? "Resume" : "Start"))
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Theme.accent)
                        .cornerRadius(Theme.cornerRadius)
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 40)
            }
        }
        .onDisappear {
            stopSession()
        }
    }

    private func toggleSession() {
        if isBreathing {
            pauseSession()
        } else {
            startSession()
        }
    }

    private func startSession() {
        isBreathing = true
        let start = Date()
        startDate = start

        // Start animation loop
        breathScale = 1.5

        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if timeRemaining > 0 {
                timeRemaining -= 1
                activeDuration += 1

                // Toggle breathing direction every 4 seconds
                if timeRemaining % 4 == 0 {
                    breathScale = breathScale == 1.0 ? 1.5 : 1.0
                    triggerHaptic()
                }
            } else {
                finishSession()
            }
        }
    }

    private func pauseSession() {
        isBreathing = false
        timer?.invalidate()
        timer = nil
        breathScale = 1.0 // Reset scale
    }

    private func stopSession() {
        pauseSession()
        // We do not save if stopped early or dismissed without finishing,
        // or we could save the partial activeDuration. Let's save partial.
        if activeDuration > 0 {
            saveSession()
        }
        activeDuration = 0
        timeRemaining = sessionDuration
    }

    private func finishSession() {
        pauseSession()
        saveSession()
        activeDuration = 0
        timeRemaining = sessionDuration
        // Optional: show a completion alert
    }

    private func saveSession() {
        let end = Date()
        let start = end.addingTimeInterval(-activeDuration)
        healthKitManager.saveMindfulSession(startDate: start, endDate: end) { success, error in
            if let error = error {
                print("Failed to save mindful session: \(error.localizedDescription)")
            } else {
                print("Mindful session saved successfully!")
            }
        }
    }

    private func triggerHaptic() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.prepare()
        generator.impactOccurred()
    }

    private func timeString(from totalSeconds: Int) -> String {
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
