import SwiftUI
import HealthKit

struct MindfulnessView: View {
    @Environment(\.presentationMode) var presentationMode

    @State private var isSessionActive = false
    @State private var accumulatedTime: TimeInterval = 0
    @State private var sessionStartDate: Date? = nil

    @State private var breathScale: CGFloat = 1.0
    @State private var displayDuration: TimeInterval = 0
    @State private var timer: Timer? = nil

    private let generator = UIImpactFeedbackGenerator(style: .medium)

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            VStack {
                HStack {
                    Spacer()
                    Button(action: {
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.gray)
                    }
                    .padding()
                }

                Spacer()

                // Meditate Title
                Text("Breathe")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(Theme.primary)
                    .padding(.bottom, 40)

                // Breath Animation
                ZStack {
                    Circle()
                        .fill(Theme.accent.opacity(0.3))
                        .frame(width: 200, height: 200)
                        .scaleEffect(breathScale)
                        .animation(.easeInOut(duration: 4.0), value: breathScale)

                    Circle()
                        .fill(Theme.accent.opacity(0.5))
                        .frame(width: 150, height: 150)
                        .scaleEffect(breathScale)
                        .animation(.easeInOut(duration: 4.0), value: breathScale)

                    Image(systemName: "wind")
                        .font(.system(size: 60))
                        .foregroundColor(.white)
                }

                Spacer()

                // Timer Display
                Text(timeString(from: displayDuration))
                    .font(.system(size: 40, weight: .semibold, design: .monospaced))
                    .foregroundColor(Theme.primary)
                    .padding()

                // Controls
                HStack(spacing: 30) {
                    Button(action: toggleSession) {
                        Image(systemName: isSessionActive ? "pause.fill" : "play.fill")
                            .font(.title)
                            .foregroundColor(.white)
                            .padding()
                            .background(Theme.accent)
                            .clipShape(Circle())
                    }

                    Button(action: endSession) {
                        Image(systemName: "stop.fill")
                            .font(.title)
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.red)
                            .clipShape(Circle())
                    }
                }
                .padding(.bottom, 50)
            }
        }
        .onDisappear {
            timer?.invalidate()
            isSessionActive = false // prevent recursive animation loop from running indefinitely
        }
    }

    private func toggleSession() {
        generator.impactOccurred()

        if isSessionActive {
            // Pause
            isSessionActive = false
            timer?.invalidate()
            timer = nil

            if let start = sessionStartDate {
                accumulatedTime += Date().timeIntervalSince(start)
            }
            sessionStartDate = nil

            // Stop breath animation and reset
            breathScale = 1.0
        } else {
            // Start
            isSessionActive = true
            sessionStartDate = Date()

            // Start timer
            timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
                if let start = sessionStartDate {
                    displayDuration = accumulatedTime + Date().timeIntervalSince(start)
                }
            }

            // Start breath animation
            breathScale = 1.5
            startBreathingAnimation()
        }
    }

    private func startBreathingAnimation() {
        guard isSessionActive else { return }

        let targetScale: CGFloat = breathScale == 1.5 ? 1.0 : 1.5
        breathScale = targetScale

        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
            startBreathingAnimation()
        }
    }

    private func endSession() {
        generator.impactOccurred()

        if isSessionActive, let start = sessionStartDate {
            accumulatedTime += Date().timeIntervalSince(start)
        }

        isSessionActive = false
        timer?.invalidate()
        timer = nil

        // Save to HealthKit
        if accumulatedTime > 0 {
            let endDate = Date()
            let startDate = endDate.addingTimeInterval(-accumulatedTime)
            HealthKitManager.shared.saveMindfulSession(startDate: startDate, endDate: endDate) { _, _ in }
        }

        presentationMode.wrappedValue.dismiss()
    }

    private func timeString(from timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
