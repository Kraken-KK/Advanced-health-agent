import SwiftUI

struct MindfulnessView: View {
    @Environment(\.dismiss) var dismiss

    @State private var accumulatedTime: TimeInterval = 0
    @State private var sessionStartDate: Date? = nil
    @State private var currentSessionDuration: TimeInterval = 0

    @State private var isSessionActive: Bool = false
    @State private var isSessionPaused: Bool = false

    @State private var breathScale: CGFloat = 1.0
    @State private var isBreathingIn: Bool = true

    @State private var timer: Timer? = nil
    @State private var animationTimer: Timer? = nil

    var totalDuration: TimeInterval {
        accumulatedTime + currentSessionDuration
    }

    var formattedDuration: String {
        let minutes = Int(totalDuration) / 60
        let seconds = Int(totalDuration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            VStack(spacing: 40) {
                // Header
                HStack {
                    Text("Mindfulness")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    Spacer()
                    Button(action: {
                        endSession()
                        dismiss()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.gray)
                    }
                }
                .padding(.horizontal)

                Spacer()

                // Breathing Animation
                ZStack {
                    Circle()
                        .fill(Theme.accent.opacity(0.3))
                        .frame(width: 200, height: 200)
                        .scaleEffect(breathScale)
                        .animation(.easeInOut(duration: 4.0).repeatForever(autoreverses: true), value: breathScale)

                    Circle()
                        .fill(Theme.accent.opacity(0.6))
                        .frame(width: 150, height: 150)

                    Text(isSessionActive ? (isBreathingIn ? "Breathe In" : "Breathe Out") : "Ready")
                        .font(.headline)
                        .foregroundColor(.white)
                }

                Spacer()

                // Timer Display
                Text(formattedDuration)
                    .font(.system(size: 48, weight: .thin, design: .monospaced))
                    .foregroundColor(.primary)

                // Controls
                HStack(spacing: 30) {
                    if isSessionActive {
                        Button(action: {
                            pauseSession()
                        }) {
                            Image(systemName: "pause.circle.fill")
                                .font(.system(size: 64))
                                .foregroundColor(.orange)
                        }
                    } else if isSessionPaused {
                        Button(action: {
                            resumeSession()
                        }) {
                            Image(systemName: "play.circle.fill")
                                .font(.system(size: 64))
                                .foregroundColor(.green)
                        }
                    } else {
                        Button(action: {
                            startSession()
                        }) {
                            Image(systemName: "play.circle.fill")
                                .font(.system(size: 64))
                                .foregroundColor(.green)
                        }
                    }

                    if isSessionActive || isSessionPaused {
                        Button(action: {
                            endSession()
                        }) {
                            Image(systemName: "stop.circle.fill")
                                .font(.system(size: 64))
                                .foregroundColor(.red)
                        }
                    }
                }
                .padding(.bottom, 50)
            }
        }
        .onDisappear {
            stopTimers()
            isSessionActive = false
        }
    }

    private func startSession() {
        sessionStartDate = Date()
        isSessionActive = true
        isSessionPaused = false
        startTimers()
        startAnimation()
    }

    private func pauseSession() {
        if let start = sessionStartDate {
            accumulatedTime += Date().timeIntervalSince(start)
        }
        currentSessionDuration = 0
        sessionStartDate = nil
        isSessionActive = false
        isSessionPaused = true
        stopTimers()
        stopAnimation()
    }

    private func resumeSession() {
        sessionStartDate = Date()
        isSessionActive = true
        isSessionPaused = false
        startTimers()
        startAnimation()
    }

    private func endSession() {
        if let start = sessionStartDate {
            accumulatedTime += Date().timeIntervalSince(start)
        }
        currentSessionDuration = 0

        if accumulatedTime > 0 {
            let endDate = Date()
            let startDate = endDate.addingTimeInterval(-accumulatedTime)
            HealthKitManager.shared.saveMindfulSession(startDate: startDate, endDate: endDate) { success, error in
                if !success, let error = error {
                    print("Error saving mindful session: \(error.localizedDescription)")
                } else {
                    print("Mindful session saved successfully!")
                }
            }
        }

        sessionStartDate = nil
        isSessionActive = false
        isSessionPaused = false
        accumulatedTime = 0
        stopTimers()
        stopAnimation()
        dismiss()
    }

    private func startTimers() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if let start = sessionStartDate {
                currentSessionDuration = Date().timeIntervalSince(start)
            }
        }

        animationTimer = Timer.scheduledTimer(withTimeInterval: 4.0, repeats: true) { _ in
             isBreathingIn.toggle()
        }
    }

    private func stopTimers() {
        timer?.invalidate()
        timer = nil
        animationTimer?.invalidate()
        animationTimer = nil
    }

    private func startAnimation() {
        breathScale = 1.5
        isBreathingIn = true // Start the cycle
    }

    private func stopAnimation() {
        breathScale = 1.0
        isBreathingIn = true
    }
}
