import SwiftUI

struct MindfulnessView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var healthKitManager = HealthKitManager.shared

    // Timer and State
    @State private var isActive = false
    @State private var isPaused = false
    @State private var sessionStartDate: Date?
    @State private var accumulatedTime: TimeInterval = 0
    @State private var displayDuration: TimeInterval = 0
    @State private var sessionTimer: Timer? = nil

    // Animation State
    @State private var isBreathingIn = true
    @State private var breathScale: CGFloat = 1.0
    @State private var animationTimer: Timer? = nil

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack {
                // Header
                HStack {
                    Button(action: {
                        endSession(save: false)
                        dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .font(.title2)
                            .foregroundColor(.primary)
                            .padding()
                            .background(Circle().fill(Color.gray.opacity(0.2)))
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    Text("Meditate")
                        .font(.headline)
                        .fontWeight(.bold)

                    Spacer()

                    // Invisible spacer for alignment
                    Image(systemName: "xmark")
                        .font(.title2)
                        .opacity(0)
                        .padding()
                }
                .padding()

                Spacer()

                // Animation Area
                ZStack {
                    // Outer Ring
                    Circle()
                        .stroke(Theme.accent.opacity(0.3), lineWidth: 4)
                        .frame(width: 250, height: 250)
                        .scaleEffect(breathScale)

                    // Inner Circle
                    Circle()
                        .fill(Theme.accent.opacity(0.1))
                        .frame(width: 200, height: 200)
                        .scaleEffect(breathScale)

                    // Text Instruction
                    Text(isActive ? (isBreathingIn ? "Breathe In" : "Breathe Out") : "Ready")
                        .font(.title)
                        .fontWeight(.medium)
                        .foregroundColor(Theme.accent)
                }
                .frame(height: 300)

                Spacer()

                // Timer Display
                Text(timeString(from: displayDuration))
                    .font(.system(size: 60, weight: .light, design: .monospaced))
                    .padding()

                // Controls
                HStack(spacing: 30) {
                    if isActive || isPaused {
                        Button(action: togglePause) {
                            Image(systemName: isPaused ? "play.fill" : "pause.fill")
                                .font(.title)
                                .foregroundColor(.white)
                                .frame(width: 70, height: 70)
                                .background(Circle().fill(Theme.primary))
                        }
                        .buttonStyle(.plain)

                        Button(action: { endSession(save: true) }) {
                            Image(systemName: "stop.fill")
                                .font(.title)
                                .foregroundColor(.white)
                                .frame(width: 70, height: 70)
                                .background(Circle().fill(Color.red))
                        }
                        .buttonStyle(.plain)
                    } else {
                        Button(action: startSession) {
                            Text("Start")
                                .font(.title2)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .frame(width: 150, height: 60)
                                .background(Capsule().fill(Theme.primary))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.bottom, 50)
            }
        }
        .onDisappear {
            // Clean up to prevent leaks or recursive loops
            sessionTimer?.invalidate()
            animationTimer?.invalidate()
            isActive = false
        }
    }

    // MARK: - Actions

    private func startSession() {
        isActive = true
        isPaused = false
        sessionStartDate = Date()
        accumulatedTime = 0
        displayDuration = 0
        startTimers()
    }

    private func togglePause() {
        if isPaused {
            // Resume
            isPaused = false
            sessionStartDate = Date()
            startTimers()
        } else {
            // Pause
            isPaused = true
            stopTimers()
            if let start = sessionStartDate {
                accumulatedTime += Date().timeIntervalSince(start)
            }
            sessionStartDate = nil

            // Reset state delta for animations to ensure reliable baseline
            breathScale = 1.0
        }
    }

    private func endSession(save: Bool) {
        stopTimers()

        if let start = sessionStartDate, !isPaused {
            accumulatedTime += Date().timeIntervalSince(start)
        }

        if save && accumulatedTime > 0 {
            let endDate = Date()
            let startDate = endDate.addingTimeInterval(-accumulatedTime)
            healthKitManager.saveMindfulSession(startDate: startDate, endDate: endDate) { success, error in
                if success {
                    print("Successfully saved mindful session of \(accumulatedTime) seconds")
                } else if let error = error {
                    print("Failed to save mindful session: \(error.localizedDescription)")
                }
            }
        }

        isActive = false
        isPaused = false
        sessionStartDate = nil
        accumulatedTime = 0
        displayDuration = 0
        breathScale = 1.0

        if save {
            dismiss()
        }
    }

    // MARK: - Timers

    private func startTimers() {
        // Logical Duration Tracking
        sessionTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            if let start = sessionStartDate {
                displayDuration = accumulatedTime + Date().timeIntervalSince(start)
            }
        }

        // Visual Animations
        startBreathingCycle()
        animationTimer = Timer.scheduledTimer(withTimeInterval: 8.0, repeats: true) { _ in
            startBreathingCycle()
        }
    }

    private func stopTimers() {
        sessionTimer?.invalidate()
        sessionTimer = nil

        animationTimer?.invalidate()
        animationTimer = nil
    }

    private func startBreathingCycle() {
        isBreathingIn = true
        withAnimation(.easeInOut(duration: 4.0)) {
            breathScale = 1.5
        }

        // Dispatch to handle breathe out part of cycle since withAnimation completion is complex in older SwiftUIs
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
            guard self.isActive && !self.isPaused else { return } // verify we should still animate
            self.isBreathingIn = false
            withAnimation(.easeInOut(duration: 4.0)) {
                self.breathScale = 1.0
            }
        }
    }

    // MARK: - Helpers

    private func timeString(from timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
