import SwiftUI

struct MindfulnessView: View {
    @Environment(\.dismiss) var dismiss

    @State private var isSessionActive = false
    @State private var isPaused = false
    @State private var accumulatedTime: TimeInterval = 0
    @State private var startDate: Date?
    @State private var displayDuration: TimeInterval = 0
    @State private var breathScale: CGFloat = 1.0
    @State private var isBreathingIn = false

    @State private var timer: Timer? = nil
    @State private var animationTimer: Timer? = nil

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            VStack(spacing: 40) {
                HStack {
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

                Text("Mindfulness")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)

                Spacer()

                // Breathing Animation
                ZStack {
                    Circle()
                        .fill(LinearGradient(gradient: Gradient(colors: [.purple.opacity(0.3), .blue.opacity(0.3)]), startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 250, height: 250)
                        .scaleEffect(breathScale)
                        .animation(isSessionActive && !isPaused ? Animation.easeInOut(duration: 4.0).repeatForever(autoreverses: true) : .default, value: breathScale)

                    Text(isSessionActive && !isPaused ? (isBreathingIn ? "Breathe In" : "Breathe Out") : "Ready")
                        .font(.title2)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                }

                Spacer()

                // Duration
                Text(formatTime(displayDuration))
                    .font(.system(size: 48, weight: .light, design: .monospaced))
                    .foregroundColor(.primary)
                    .padding()
                    .glassEffect()

                // Controls
                HStack(spacing: 30) {
                    if !isSessionActive {
                        Button(action: startSession) {
                            Image(systemName: "play.circle.fill")
                                .font(.system(size: 64))
                                .foregroundColor(.purple)
                        }
                    } else {
                        Button(action: isPaused ? resumeSession : pauseSession) {
                            Image(systemName: isPaused ? "play.circle.fill" : "pause.circle.fill")
                                .font(.system(size: 64))
                                .foregroundColor(isPaused ? .green : .orange)
                        }

                        Button(action: stopSession) {
                            Image(systemName: "stop.circle.fill")
                                .font(.system(size: 64))
                                .foregroundColor(.red)
                        }
                    }
                }
                .padding(.bottom, 40)
            }
        }
        .onDisappear {
            timer?.invalidate()
            animationTimer?.invalidate()
            isSessionActive = false
        }
    }

    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private func startSession() {
        isSessionActive = true
        isPaused = false
        accumulatedTime = 0
        displayDuration = 0
        startDate = Date()

        startTimers()
    }

    private func resumeSession() {
        isPaused = false
        startDate = Date()

        startTimers()
    }

    private func startTimers() {
        // Animation states
        isBreathingIn = true
        breathScale = 1.5

        // Session duration timer
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if let start = startDate {
                displayDuration = accumulatedTime + Date().timeIntervalSince(start)
            }
        }

        // Animation logic timer (4s in, 4s out = 8s total cycle)
        animationTimer?.invalidate()
        animationTimer = Timer.scheduledTimer(withTimeInterval: 4.0, repeats: true) { _ in
            isBreathingIn.toggle()
        }
    }

    private func pauseSession() {
        isPaused = true
        if let start = startDate {
            accumulatedTime += Date().timeIntervalSince(start)
        }
        startDate = nil

        timer?.invalidate()
        animationTimer?.invalidate()

        // Reset animation state smoothly
        breathScale = 1.0
        isBreathingIn = false
    }

    private func stopSession() {
        pauseSession()
        isSessionActive = false

        let totalDuration = accumulatedTime
        let end = Date()
        let start = end.addingTimeInterval(-totalDuration)

        if totalDuration > 0 {
            HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: end) { success, error in
                if let error = error {
                    print("Failed to save mindful session: \(error.localizedDescription)")
                } else {
                    print("Successfully saved mindful session of \(totalDuration) seconds")
                }
            }
        }

        dismiss()
    }
}
