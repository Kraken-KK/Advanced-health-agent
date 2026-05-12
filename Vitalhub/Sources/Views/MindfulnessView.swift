import SwiftUI

struct MindfulnessView: View {
    @Environment(\.dismiss) var dismiss
    @State private var isActive = false
    @State private var sessionTimer: Timer?
    @State private var startDate = Date()
    @State private var timeElapsed: TimeInterval = 0
    @State private var isCompleted = false
    @State private var lastHapticCycle = -1

    // Configurable meditation duration
    let duration: TimeInterval = 60 * 5 // 5 minutes

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack {
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .font(.title2)
                            .foregroundColor(.primary)
                            .padding()
                            .background(Color.white.opacity(0.1))
                            .clipShape(Circle())
                    }
                    Spacer()
                }
                .padding()

                Spacer()

                // Meditation Guide / Breathing Animation
                ZStack {
                    // Outer ripple
                    Circle()
                        .stroke(Theme.accent.opacity(isActive ? 0.0 : 0.4), lineWidth: 2)
                        .frame(width: isActive ? 300 : 100, height: isActive ? 300 : 100)
                        .scaleEffect(isActive ? 1.5 : 1.0)
                        .opacity(isActive ? 0.0 : 1.0)

                    // Middle ripple
                    Circle()
                        .stroke(Theme.accent.opacity(isActive ? 0.1 : 0.6), lineWidth: 4)
                        .frame(width: isActive ? 200 : 100, height: isActive ? 200 : 100)
                        .scaleEffect(isActive ? 1.2 : 1.0)
                        .opacity(isActive ? 0.2 : 1.0)

                    // Core orb
                    Circle()
                        .fill(
                            LinearGradient(gradient: Gradient(colors: [Theme.accent, Theme.accent.opacity(0.6)]), startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .frame(width: 120, height: 120)
                        .shadow(color: Theme.accent.opacity(0.5), radius: isActive ? 30 : 10, x: 0, y: 0)

                    Text(isActive ? (Int(timeElapsed) % 8 < 4 ? "Inhale" : "Exhale") : "Inhale")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .animation(nil, value: timeElapsed)
                }
                .animation(isActive ? .easeInOut(duration: 4.0).repeatForever(autoreverses: true) : .easeOut(duration: 1.0), value: isActive)

                Spacer()

                // Timer Text
                Text(timeString(time: duration - timeElapsed))
                    .font(.system(size: 48, weight: .thin, design: .rounded))
                    .padding()

                // Controls
                Button(action: toggleSession) {
                    Text(isActive ? "Pause" : "Start")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.horizontal, 40)
                        .padding(.vertical, 15)
                        .background(isActive ? Color.orange : Theme.accent)
                        .cornerRadius(30)
                        .shadow(color: (isActive ? Color.orange : Theme.accent).opacity(0.3), radius: 10, x: 0, y: 5)
                }
                .padding(.bottom, 40)
            }
        }
        .onDisappear {
            sessionTimer?.invalidate()
            sessionTimer = nil
        }
        .alert(isPresented: $isCompleted) {
            Alert(
                title: Text("Session Complete"),
                message: Text("Great job taking time for yourself. Your mindful session has been saved to Apple Health."),
                dismissButton: .default(Text("Done")) {
                    dismiss()
                }
            )
        }
    }

    private func toggleSession() {
        HapticsManager.shared.impact(style: .medium)

        if isActive {
            // Pause
            sessionTimer?.invalidate()
            sessionTimer = nil
            isActive = false
        } else {
            // Start or Resume
            if timeElapsed == 0 {
                startDate = Date()
            } else {
                startDate = Date().addingTimeInterval(-timeElapsed)
            }

            isActive = true

            sessionTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
                let newTimeElapsed = Date().timeIntervalSince(startDate)
                if newTimeElapsed >= duration {
                    finishSession()
                } else {
                    timeElapsed = newTimeElapsed

                    // Precise haptic sync with breathing cycle (8s total per cycle, inhale/exhale every 4s)
                    let currentCycle = Int(newTimeElapsed / 4.0)
                    if currentCycle != lastHapticCycle {
                        lastHapticCycle = currentCycle
                        HapticsManager.shared.impact(style: .soft)
                    }
                }
            }
        }
    }

    private func finishSession() {
        sessionTimer?.invalidate()
        sessionTimer = nil
        isActive = false
        timeElapsed = duration

        HapticsManager.shared.notification(type: .success)

        HealthKitManager.shared.saveMindfulSession(startDate: startDate, endDate: Date()) { success, error in
            DispatchQueue.main.async {
                if success {
                    print("Mindful session saved.")
                } else if let error = error {
                    print("Error saving mindful session: \(error.localizedDescription)")
                }
                isCompleted = true
            }
        }
    }

    private func timeString(time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
