import SwiftUI

struct MindfulnessView: View {
    @Environment(\.dismiss) var dismiss

    @State private var isSessionActive = false
    @State private var sessionStartDate: Date?
    @State private var accumulatedTime: TimeInterval = 0
    @State private var displayDuration: TimeInterval = 0

    // Animation states
    @State private var isBreathingIn = false
    @State private var breathScale: CGFloat = 1.0

    @State private var timer: Timer? = nil
    @State private var animationTimer: Timer? = nil

    private let breathDuration: TimeInterval = 4.0

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack(spacing: 40) {
                // Header
                HStack {
                    Spacer()
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.largeTitle)
                            .foregroundColor(.gray)
                    }
                }
                .padding()

                Spacer()

                // Breathing Circle Animation
                ZStack {
                    Circle()
                        .fill(Theme.accent.opacity(0.2))
                        .frame(width: 250, height: 250)
                        .scaleEffect(breathScale)

                    Circle()
                        .fill(Theme.accent.opacity(0.5))
                        .frame(width: 200, height: 200)
                        .scaleEffect(breathScale)

                    Text(isSessionActive ? (isBreathingIn ? "Breathe In" : "Breathe Out") : "Ready")
                        .font(.title)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                }
                .padding()

                // Timer Display
                Text(timeString(from: displayDuration))
                    .font(.system(size: 48, weight: .light, design: .monospaced))
                    .padding()
                    .glassEffect()

                Spacer()

                // Controls
                HStack(spacing: 30) {
                    if isSessionActive || accumulatedTime > 0 {
                        Button(action: endSession) {
                            Text("End")
                                .font(.title3)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .frame(width: 100, height: 50)
                                .background(Color.red.opacity(0.8))
                                .cornerRadius(25)
                        }
                    }

                    Button(action: toggleSession) {
                        Text(isSessionActive ? "Pause" : (accumulatedTime > 0 ? "Resume" : "Start"))
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .frame(width: 140, height: 60)
                            .background(Theme.accent)
                            .cornerRadius(30)
                            .shadow(color: Theme.accent.opacity(0.5), radius: 10, x: 0, y: 5)
                    }
                }
                .padding(.bottom, 50)
            }
        }
        .onDisappear {
            // Clean up timers if view is dismissed unexpectedly
            timer?.invalidate()
            animationTimer?.invalidate()
        }
    }

    private func toggleSession() {
        if isSessionActive {
            // Pause
            isSessionActive = false
            if let start = sessionStartDate {
                accumulatedTime += Date().timeIntervalSince(start)
            }
            sessionStartDate = nil
            timer?.invalidate()

            // Pause animation
            animationTimer?.invalidate()
            withAnimation(.easeInOut(duration: 1.0)) {
                breathScale = 1.0
            }
            isBreathingIn = false

        } else {
            // Start/Resume
            isSessionActive = true
            sessionStartDate = Date()

            // Duration timer
            timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
                if let start = sessionStartDate {
                    displayDuration = accumulatedTime + Date().timeIntervalSince(start)
                }
            }

            // Animation timer
            startBreathingAnimation()
        }

        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }

    private func startBreathingAnimation() {
        // Initial state
        isBreathingIn = true
        withAnimation(.easeInOut(duration: breathDuration)) {
            breathScale = 1.5
        }

        // Loop
        animationTimer = Timer.scheduledTimer(withTimeInterval: breathDuration, repeats: true) { _ in
            isBreathingIn.toggle()
            withAnimation(.easeInOut(duration: breathDuration)) {
                breathScale = isBreathingIn ? 1.5 : 1.0
            }
        }
    }

    private func endSession() {
        // Finalize time
        isSessionActive = false
        timer?.invalidate()
        animationTimer?.invalidate()

        if let start = sessionStartDate {
            accumulatedTime += Date().timeIntervalSince(start)
        }
        sessionStartDate = nil

        let totalDuration = accumulatedTime

        // Reset state for UI immediately
        accumulatedTime = 0
        displayDuration = 0
        withAnimation(.easeInOut(duration: 1.0)) {
            breathScale = 1.0
        }
        isBreathingIn = false

        let generator = UINotificationFeedbackGenerator()

        // Save to HealthKit if meaningful duration (e.g. > 10 seconds)
        if totalDuration > 10 {
            let endDate = Date()
            let startDate = endDate.addingTimeInterval(-totalDuration)

            HealthKitManager.shared.saveMindfulSession(startDate: startDate, endDate: endDate) { success, _ in
                if success {
                    generator.notificationOccurred(.success)
                    dismiss()
                } else {
                    generator.notificationOccurred(.error)
                }
            }
        } else {
            generator.notificationOccurred(.warning)
            dismiss()
        }
    }

    private func timeString(from timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
