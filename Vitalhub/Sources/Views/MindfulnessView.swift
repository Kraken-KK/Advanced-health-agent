import SwiftUI

struct MindfulnessView: View {
    @Environment(\.dismiss) var dismiss

    @State private var isSessionActive = false
    @State private var isPaused = false
    @State private var breathScale: CGFloat = 1.0
    @State private var isBreathingIn = true

    @State private var sessionStartDate: Date?
    @State private var accumulatedTime: TimeInterval = 0
    @State private var displayDuration: TimeInterval = 0

    @State private var timer: Timer? = nil
    @State private var animationTimer: Timer? = nil

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            VStack {
                // Header
                HStack {
                    Text("Mindful Breathing")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    Spacer()
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.gray)
                    }
                }
                .padding()

                Spacer()

                // Breathing Animation Area
                ZStack {
                    Circle()
                        .fill(Theme.primary.opacity(0.3))
                        .scaleEffect(breathScale)
                        .frame(width: 200, height: 200)
                        .animation(.easeInOut(duration: 4.0), value: breathScale)

                    Text(isBreathingIn ? "Breathe In" : "Breathe Out")
                        .font(.title2)
                        .fontWeight(.medium)
                        .foregroundColor(Theme.primary)
                }

                Spacer()

                // Duration Display
                Text(formatDuration(displayDuration))
                    .font(.system(size: 48, weight: .light, design: .monospaced))
                    .padding()

                // Controls
                HStack(spacing: 30) {
                    if !isSessionActive && accumulatedTime == 0 {
                        Button(action: startSession) {
                            Text("Start")
                                .font(.title3)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .frame(width: 120, height: 50)
                                .background(Theme.accent)
                                .cornerRadius(25)
                        }
                    } else {
                        Button(action: isPaused ? resumeSession : pauseSession) {
                            Image(systemName: isPaused ? "play.fill" : "pause.fill")
                                .font(.title)
                                .foregroundColor(.white)
                                .frame(width: 60, height: 60)
                                .background(Theme.accent)
                                .clipShape(Circle())
                        }

                        Button(action: endSession) {
                            Text("End")
                                .font(.title3)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .frame(width: 120, height: 50)
                                .background(Color.red)
                                .cornerRadius(25)
                        }
                    }
                }
                .padding(.bottom, 50)
            }
        }
        .onDisappear {
            timer?.invalidate()
            animationTimer?.invalidate()
            isSessionActive = false
        }
    }

    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private func triggerHaptic() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }

    private func startSession() {
        triggerHaptic()
        isSessionActive = true
        isPaused = false
        sessionStartDate = Date()

        startTimers()
    }

    private func pauseSession() {
        triggerHaptic()
        isPaused = true

        if let start = sessionStartDate {
            accumulatedTime += Date().timeIntervalSince(start)
        }

        timer?.invalidate()
        animationTimer?.invalidate()

        // Reset breath state for a clean resume
        breathScale = 1.0
        isBreathingIn = true
    }

    private func resumeSession() {
        triggerHaptic()
        isPaused = false
        sessionStartDate = Date()

        startTimers()
    }

    private func endSession() {
        triggerHaptic()
        timer?.invalidate()
        animationTimer?.invalidate()

        if !isPaused, let start = sessionStartDate {
             accumulatedTime += Date().timeIntervalSince(start)
        }

        if accumulatedTime > 0 {
            let end = Date()
            let start = end.addingTimeInterval(-accumulatedTime)
            HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: end) { success, error in
                if success {
                    print("Successfully saved mindful session to HealthKit.")
                } else if let error = error {
                    print("Error saving mindful session: \(error.localizedDescription)")
                }
            }
        }

        isSessionActive = false
        dismiss()
    }

    private func startTimers() {
        // Duration Timer
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            if let start = sessionStartDate {
                displayDuration = accumulatedTime + Date().timeIntervalSince(start)
            }
        }

        // Animation Timer
        // Trigger initial animation
        withAnimation {
            breathScale = 1.5
        }

        animationTimer = Timer.scheduledTimer(withTimeInterval: 4.0, repeats: true) { _ in
            isBreathingIn.toggle()
            withAnimation {
                breathScale = isBreathingIn ? 1.5 : 1.0
            }
        }
    }
}
