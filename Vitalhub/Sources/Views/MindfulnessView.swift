import SwiftUI
import Combine

struct MindfulnessView: View {
    @Environment(\.dismiss) var dismiss

    @State private var timer: Timer?
    @State private var startDate: Date?
    @State private var elapsedTime: TimeInterval = 0
    @State private var lastHapticCycle = -1

    let totalDuration: TimeInterval = 60 // 1 minute session
    let breathingCycleDuration: TimeInterval = 8 // 4 seconds in, 4 seconds out

    var timeRemaining: Int {
        max(0, Int(totalDuration - elapsedTime))
    }

    var isBreathingIn: Bool {
        // Derive state dynamically from elapsed time to ensure perfect synchronization
        Int(elapsedTime) % Int(breathingCycleDuration) < Int(breathingCycleDuration / 2)
    }

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            VStack {
                HStack {
                    Spacer()
                    Button(action: {
                        stopSession()
                        dismiss()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.gray)
                    }
                    .padding()
                }

                Spacer()

                Text(isBreathingIn ? "Breathe In" : "Breathe Out")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(Theme.textPrimary)
                    .animation(nil, value: isBreathingIn) // Prevent text from cross-fading

                Spacer()

                ZStack {
                    Circle()
                        .fill(Theme.primary.opacity(0.3))
                        .frame(width: 300, height: 300)
                        .scaleEffect(isBreathingIn ? 1.0 : 0.5)
                        .animation(.easeInOut(duration: breathingCycleDuration / 2), value: isBreathingIn)
                        .modifier(GlassModifier(cornerRadius: 150, opacity: 0.8))

                    Circle()
                        .fill(Theme.accent.opacity(0.5))
                        .frame(width: 200, height: 200)
                        .scaleEffect(isBreathingIn ? 1.0 : 0.4)
                        .animation(.easeInOut(duration: breathingCycleDuration / 2), value: isBreathingIn)

                    Text(String(format: "%02d:%02d", timeRemaining / 60, timeRemaining % 60))
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .foregroundColor(Theme.textPrimary)
                }

                Spacer()
                Spacer()
            }
        }
        .onAppear {
            startSession()
        }
        .onDisappear {
            stopSession()
        }
    }

    private func startSession() {
        let now = Date()
        startDate = now
        elapsedTime = 0
        lastHapticCycle = -1

        // Initial haptic
        HapticsManager.shared.impact(style: .medium)

        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            guard let startDate = startDate else { return }

            let newElapsedTime = Date().timeIntervalSince(startDate)
            self.elapsedTime = newElapsedTime

            // Trigger haptics on cycle transitions (breathe in / breathe out)
            let currentCycle = Int(newElapsedTime / (breathingCycleDuration / 2))
            if currentCycle > lastHapticCycle {
                lastHapticCycle = currentCycle
                HapticsManager.shared.impact(style: .soft)
            }

            // Check for completion
            if newElapsedTime >= totalDuration {
                completeSession()
            }
        }
    }

    private func stopSession() {
        timer?.invalidate()
        timer = nil
    }

    private func completeSession() {
        stopSession()

        // Notification haptic for completion
        HapticsManager.shared.notification(type: .success)

        if let start = startDate {
            HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: Date()) { success, error in
                if success {
                    print("Mindful session saved successfully.")
                } else if let error = error {
                    print("Failed to save mindful session: \(error.localizedDescription)")
                }
            }
        }

        // Auto-dismiss after a short delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            dismiss()
        }
    }
}
