import SwiftUI

struct MindfulnessView: View {
    @Environment(\.dismiss) var dismiss
    @State private var isBreathing = false
    @State private var sessionActive = false
    @State private var elapsedTime: TimeInterval = 0
    @State private var sessionDuration: TimeInterval = 60 // Default 1 minute
    @State private var timer: Timer?
    @State private var startDate: Date?
    @State private var scale: CGFloat = 1.0
    @State private var promptText = "Ready to relax?"

    // Breathing configuration
    let inhaleDuration: TimeInterval = 4.0
    let exhaleDuration: TimeInterval = 4.0

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            VStack {
                HStack {
                    Button(action: {
                        endSession()
                        dismiss()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    Spacer()
                    Text("Mindfulness")
                        .font(.headline)
                        .foregroundColor(.white)
                    Spacer()
                    // Invisible placeholder for alignment
                    Image(systemName: "xmark.circle.fill")
                        .font(.title)
                        .foregroundColor(.clear)
                }
                .padding()

                Spacer()

                // Breathing Visualization
                ZStack {
                    Circle()
                        .fill(Theme.glassGradient)
                        .frame(width: 200, height: 200)
                        .scaleEffect(scale)
                        .opacity(isBreathing ? 0.8 : 0.4)
                        .animation(sessionActive ? .easeInOut(duration: inhaleDuration) : .easeOut(duration: 1.0), value: scale)
                        .animation(sessionActive ? .easeInOut(duration: inhaleDuration) : .easeOut(duration: 1.0), value: isBreathing)

                    Circle()
                        .stroke(Color.white.opacity(0.3), lineWidth: 2)
                        .frame(width: 220, height: 220)
                        .scaleEffect(scale * 1.1)
                        .opacity(sessionActive ? 1.0 : 0.0)
                        .animation(sessionActive ? .easeInOut(duration: inhaleDuration) : .easeOut(duration: 1.0), value: scale)

                    Text(promptText)
                        .font(.title2)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding()
                }

                Spacer()

                // Session Controls and Stats
                VStack(spacing: 30) {
                    if sessionActive {
                        Text(timeString(from: sessionDuration - elapsedTime))
                            .font(.system(size: 48, weight: .thin, design: .monospaced))
                            .foregroundColor(.white)
                    } else {
                        VStack {
                            Text("Session Duration")
                                .foregroundColor(.white.opacity(0.8))
                            HStack {
                                Button(action: { if sessionDuration > 60 { sessionDuration -= 60 } }) {
                                    Image(systemName: "minus.circle.fill")
                                        .foregroundColor(.white)
                                        .font(.title)
                                }
                                Text("\(Int(sessionDuration / 60)) min")
                                    .font(.title)
                                    .foregroundColor(.white)
                                    .frame(width: 100)
                                Button(action: { if sessionDuration < 3600 { sessionDuration += 60 } }) {
                                    Image(systemName: "plus.circle.fill")
                                        .foregroundColor(.white)
                                        .font(.title)
                                }
                            }
                        }
                    }

                    Button(action: {
                        if sessionActive {
                            endSession()
                        } else {
                            startSession()
                        }
                    }) {
                        Text(sessionActive ? "End Session" : "Start Breathing")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(sessionActive ? Color.red.opacity(0.8) : Color.purple.opacity(0.8))
                            .cornerRadius(15)
                            .modifier(GlassModifier())
                    }
                    .padding(.horizontal, 40)
                }
                .padding(.bottom, 50)
            }
        }
        .onDisappear {
            endSession()
        }
    }

    private func startSession() {
        sessionActive = true
        elapsedTime = 0
        startDate = Date()

        let startDateForHealthKit = Date() // Capture start time for HealthKit

        // Haptic feedback for session start
        HapticsManager.shared.notification(type: .success)

        // Initial state
        triggerInhale()

        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            guard let start = startDate else { return }
            let elapsed = Date().timeIntervalSince(start)
            elapsedTime = elapsed

            // Check for session completion
            if elapsed >= sessionDuration {
                completeSession(startDate: startDateForHealthKit)
                return
            }

            // Manage breathing cycles
            let cycleDuration = inhaleDuration + exhaleDuration
            let cycleTime = elapsed.truncatingRemainder(dividingBy: cycleDuration)

            // We use state transitions to drive the animation
            if cycleTime < 0.2 && !isBreathing {
                triggerInhale()
            } else if cycleTime >= inhaleDuration && cycleTime < inhaleDuration + 0.2 && isBreathing {
                triggerExhale()
            }
        }
    }

    private func triggerInhale() {
        isBreathing = true
        scale = 1.5
        promptText = "Inhale..."
        HapticsManager.shared.impact(style: .soft)
    }

    private func triggerExhale() {
        isBreathing = false
        scale = 1.0
        promptText = "Exhale..."
        HapticsManager.shared.impact(style: .light)
    }

    private func endSession() {
        sessionActive = false
        isBreathing = false
        scale = 1.0
        promptText = "Ready to relax?"
        timer?.invalidate()
        timer = nil
    }

    private func completeSession(startDate: Date) {
        endSession()
        promptText = "Session Complete"
        HapticsManager.shared.notification(type: .success)

        // Save to HealthKit
        HealthKitManager.shared.saveMindfulSession(startDate: startDate, endDate: Date()) { success, error in
            if success {
                print("Mindful session saved successfully.")
            } else if let error = error {
                print("Error saving mindful session: \(error.localizedDescription)")
            }
        }
    }

    private func timeString(from interval: TimeInterval) -> String {
        let maxInterval = max(0, interval)
        let minutes = Int(maxInterval) / 60
        let seconds = Int(maxInterval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

// Ensure GlassModifier is used correctly if it exists, otherwise define a simple fallback if needed.
// According to memories, we should use `.modifier(GlassModifier())`
