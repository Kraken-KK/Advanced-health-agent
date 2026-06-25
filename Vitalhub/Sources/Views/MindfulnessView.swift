import SwiftUI
import HealthKit

struct MindfulnessView: View {
    @Environment(\.dismiss) var dismiss

    // Session State
    @State private var isSessionActive = false
    @State private var isPaused = false
    @State private var accumulatedTime: TimeInterval = 0
    @State private var displayDuration: TimeInterval = 0
    @State private var sessionStartDate: Date? = nil
    @State private var timer: Timer? = nil

    // Animation State
    @State private var isBreathingIn = true
    @State private var breathScale: CGFloat = 1.0
    @State private var animationTimer: Timer? = nil

    var body: some View {
        ZStack {
            // Background
            Theme.background.ignoresSafeArea()

            VStack(spacing: 40) {
                // Header
                HStack {
                    Spacer()
                    Button(action: {
                        finishSession(dismissing: true)
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.gray)
                    }
                    .padding()
                }

                Text("Mindful Breathing")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)

                Spacer()

                // Breathing Animation
                ZStack {
                    Circle()
                        .fill(Theme.accent.opacity(0.3))
                        .frame(width: 150, height: 150)
                        .scaleEffect(breathScale)

                    Circle()
                        .fill(Theme.accent.opacity(0.5))
                        .frame(width: 100, height: 100)
                        .scaleEffect(breathScale)

                    Text(isBreathingIn ? "Breathe In" : "Breathe Out")
                        .font(.headline)
                        .foregroundColor(.white)
                        .opacity(isSessionActive && !isPaused ? 1 : 0)
                }
                .frame(height: 300)

                // Timer Display
                Text(formatTime(displayDuration))
                    .font(.system(size: 60, weight: .light, design: .monospaced))
                    .foregroundColor(.primary)

                Spacer()

                // Controls
                HStack(spacing: 30) {
                    if !isSessionActive {
                        Button(action: startSession) {
                            Text("Start")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .frame(width: 120, height: 50)
                                .background(Theme.glassGradient)
                                .cornerRadius(25)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 25)
                                        .stroke(Color.white.opacity(0.5), lineWidth: 1)
                                )
                        }
                    } else {
                        Button(action: isPaused ? resumeSession : pauseSession) {
                            Text(isPaused ? "Resume" : "Pause")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .frame(width: 120, height: 50)
                                .background(Theme.glassGradient)
                                .cornerRadius(25)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 25)
                                        .stroke(Color.white.opacity(0.5), lineWidth: 1)
                                )
                        }

                        Button(action: { finishSession(dismissing: true) }) {
                            Text("Finish")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .frame(width: 120, height: 50)
                                .background(Color.red.opacity(0.7))
                                .cornerRadius(25)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 25)
                                        .stroke(Color.white.opacity(0.5), lineWidth: 1)
                                )
                        }
                    }
                }
                .padding(.bottom, 50)
            }
        }
        .onDisappear {
            finishSession(dismissing: false)
        }
    }

    // MARK: - Logic

    private func startSession() {
        isSessionActive = true
        isPaused = false
        accumulatedTime = 0
        displayDuration = 0
        sessionStartDate = Date()

        startTimers()
    }

    private func pauseSession() {
        isPaused = true
        stopTimers()

        if let start = sessionStartDate {
            accumulatedTime += Date().timeIntervalSince(start)
        }
        sessionStartDate = nil

        // Reset animation state for a clean resume
        withAnimation(.easeInOut(duration: 1.0)) {
            breathScale = 1.0
        }
    }

    private func resumeSession() {
        isPaused = false
        sessionStartDate = Date()

        startTimers()
    }

    private func finishSession(dismissing: Bool) {
        if let start = sessionStartDate {
            accumulatedTime += Date().timeIntervalSince(start)
        }

        stopTimers()

        if accumulatedTime > 0 {
            let end = Date()
            let start = end.addingTimeInterval(-accumulatedTime)
            HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: end) { _, _ in }
        }

        isSessionActive = false
        isPaused = false
        accumulatedTime = 0
        displayDuration = 0
        sessionStartDate = nil
        breathScale = 1.0

        if dismissing {
            dismiss()
        }
    }

    private func startTimers() {
        // Duration Timer
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            if let start = sessionStartDate {
                displayDuration = accumulatedTime + Date().timeIntervalSince(start)
            }
        }

        // Animation Loop (8 seconds total: 4s in, 4s out)
        isBreathingIn = true
        withAnimation(.easeInOut(duration: 4.0)) {
            breathScale = 1.5
        }

        animationTimer = Timer.scheduledTimer(withTimeInterval: 8.0, repeats: true) { _ in
            isBreathingIn = true
            withAnimation(.easeInOut(duration: 4.0)) {
                breathScale = 1.5
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
                if !isPaused && isSessionActive {
                    isBreathingIn = false
                    withAnimation(.easeInOut(duration: 4.0)) {
                        breathScale = 1.0
                    }
                }
            }
        }

        // Trigger the initial "out" phase after 4 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
            if !isPaused && isSessionActive {
                isBreathingIn = false
                withAnimation(.easeInOut(duration: 4.0)) {
                    breathScale = 1.0
                }
            }
        }
    }

    private func stopTimers() {
        timer?.invalidate()
        timer = nil
        animationTimer?.invalidate()
        animationTimer = nil
    }

    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
