import SwiftUI

struct MindfulnessView: View {
    @State private var isBreathing = false
    @State private var sessionActive = false
    @State private var sessionDuration: TimeInterval = 0
    @State private var sessionStartDate: Date?
    @State private var timer: Timer?
    @State private var lastBreathCycle: Int = 0

    private let healthKitManager = HealthKitManager.shared
    private let breathDuration: TimeInterval = 4.0

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            VStack(spacing: 40) {
                Text("Mindful Minutes")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(Theme.primary)

                Text(timeString(from: sessionDuration))
                    .font(.system(size: 60, weight: .light, design: .monospaced))
                    .foregroundColor(Theme.primary)
                    .padding()
                    .background(Theme.glassGradient)
                    .modifier(GlassModifier())

                ZStack {
                    Circle()
                        .fill(Theme.accent.opacity(0.3))
                        .frame(width: 250, height: 250)
                        .scaleEffect(isBreathing ? 1.2 : 0.8)

                    Circle()
                        .fill(Theme.accent.opacity(0.5))
                        .frame(width: 200, height: 200)
                        .scaleEffect(isBreathing ? 1.3 : 0.7)

                    Circle()
                        .fill(Theme.accent)
                        .frame(width: 150, height: 150)
                        .scaleEffect(isBreathing ? 1.4 : 0.6)
                        .overlay(
                            Text(sessionActive ? (isBreathing ? "Breathe In" : "Breathe Out") : "Ready")
                                .font(.headline)
                                .foregroundColor(.white)
                                .animation(nil, value: isBreathing)
                        )
                }
                .animation(sessionActive ? .easeInOut(duration: breathDuration) : .easeOut(duration: 1), value: isBreathing)
                .padding(.vertical, 40)

                Button(action: toggleSession) {
                    Text(sessionActive ? "End Session" : "Start Session")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(sessionActive ? Color.red.opacity(0.8) : Theme.accent)
                        .cornerRadius(Theme.cornerRadius)
                }
                .padding(.horizontal, 40)
            }
        }
        .onDisappear {
            if sessionActive {
                toggleSession()
            }
        }
    }

    private func toggleSession() {
        // Native Apple API for Haptics as requested
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.prepare()
        generator.impactOccurred()

        if sessionActive {
            endSession()
        } else {
            startSession()
        }
    }

    private func startSession() {
        sessionActive = true
        sessionStartDate = Date()
        sessionDuration = 0
        isBreathing = true
        lastBreathCycle = 0

        timer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { _ in
            if let startDate = sessionStartDate {
                sessionDuration = Date().timeIntervalSince(startDate)
                let currentCycle = Int(sessionDuration / breathDuration)
                if currentCycle > lastBreathCycle {
                    lastBreathCycle = currentCycle
                    isBreathing.toggle()
                }
            }
        }
    }

    private func endSession() {
        sessionActive = false
        isBreathing = false
        timer?.invalidate()
        timer = nil

        if let startDate = sessionStartDate, sessionDuration > 60 { // Minimum 1 minute to save
            healthKitManager.saveMindfulSession(startDate: startDate, endDate: Date()) { success, error in
                if success {
                    print("Mindful session saved successfully.")
                    // Success Haptic
                    let successGenerator = UINotificationFeedbackGenerator()
                    successGenerator.notificationOccurred(.success)
                } else {
                    print("Failed to save mindful session: \(error?.localizedDescription ?? "Unknown error")")
                }
            }
        }

        sessionStartDate = nil
        sessionDuration = 0
    }

    private func timeString(from timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
