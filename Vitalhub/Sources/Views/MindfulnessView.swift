import SwiftUI
import HealthKit

struct MindfulnessView: View {
    @State private var isMeditating = false
    @State private var timer: Timer?
    @State private var startDate: Date?
    @State private var elapsedTime: TimeInterval = 0
    @State private var animationScale: CGFloat = 1.0

    let feedbackGenerator = UIImpactFeedbackGenerator(style: .medium)

    var body: some View {
        NavigationView {
            ZStack {
                Theme.backgroundGradient.ignoresSafeArea()

                VStack(spacing: 40) {
                    Text("Mindfulness")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(Theme.textPrimary)

                    Spacer()

                    // Breathing Animation
                    ZStack {
                        Circle()
                            .fill(Color.purple.opacity(0.3))
                            .frame(width: 200, height: 200)
                            .scaleEffect(animationScale)

                        Circle()
                            .fill(Color.purple.opacity(0.5))
                            .frame(width: 150, height: 150)
                            .scaleEffect(animationScale * 0.8)

                        Text(isMeditating ? "Breathe" : "Ready")
                            .font(.title)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                    }
                    .frame(height: 300)

                    Text(timeString(from: elapsedTime))
                        .font(.system(size: 40, weight: .semibold, design: .monospaced))
                        .foregroundColor(Theme.textPrimary)

                    Spacer()

                    Button(action: toggleMeditation) {
                        Text(isMeditating ? "Stop Session" : "Start Session")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(isMeditating ? Color.red : Theme.primaryAccent)
                            .cornerRadius(15)
                    }
                    .padding(.horizontal, 40)
                    .padding(.bottom, 50)
                }
            }
        }
    }

    private func toggleMeditation() {
        feedbackGenerator.impactOccurred()

        if isMeditating {
            stopMeditation()
        } else {
            startMeditation()
        }
    }

    private func startMeditation() {
        isMeditating = true
        startDate = Date()
        elapsedTime = 0

        // Timer for duration tracking
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if let start = startDate {
                elapsedTime = Date().timeIntervalSince(start)
            }
        }

        // Start smooth breathing animation
        withAnimation(Animation.easeInOut(duration: 4.0).repeatForever(autoreverses: true)) {
            animationScale = 1.5
        }
    }

    private func stopMeditation() {
        isMeditating = false
        timer?.invalidate()
        timer = nil

        // Stop animation
        withAnimation(.easeOut(duration: 1.0)) {
            animationScale = 1.0
        }

        if let start = startDate {
            let end = Date()
            HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: end) { success, error in
                if let error = error {
                    print("Failed to save mindful session: \(error.localizedDescription)")
                } else if success {
                    print("Successfully saved mindful session to HealthKit")
                }
            }
        }

        startDate = nil
    }

    private func timeString(from timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
