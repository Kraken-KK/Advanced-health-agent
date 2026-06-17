import SwiftUI

struct MindfulnessView: View {
    @Environment(\.presentationMode) var presentationMode

    @State private var isSessionActive = false
    @State private var displayDuration: TimeInterval = 0
    @State private var accumulatedTime: TimeInterval = 0
    @State private var startDate: Date? = nil
    @State private var breathScale: CGFloat = 1.0

    @State private var timer: Timer? = nil
    @State private var animationTimer: Timer? = nil

    let hapticGenerator = UIImpactFeedbackGenerator(style: .soft)

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            VStack {
                HStack {
                    Button(action: {
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .font(.title2)
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.black.opacity(0.3))
                            .clipShape(Circle())
                    }
                    Spacer()
                }
                .padding()

                Spacer()

                ZStack {
                    Circle()
                        .fill(Theme.primary.opacity(0.3))
                        .frame(width: 150, height: 150)
                        .scaleEffect(breathScale)
                        .glassEffect()

                    Circle()
                        .fill(Theme.accent.opacity(0.5))
                        .frame(width: 100, height: 100)
                        .scaleEffect(breathScale)
                        .glassEffect()
                }

                Spacer()

                Text(timeString(from: displayDuration))
                    .font(.system(size: 64, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
                    .padding()

                HStack(spacing: 30) {
                    Button(action: toggleSession) {
                        Image(systemName: isSessionActive ? "pause.fill" : "play.fill")
                            .font(.title)
                            .foregroundColor(.white)
                            .frame(width: 80, height: 80)
                            .background(isSessionActive ? Color.orange : Theme.primary)
                            .clipShape(Circle())
                            .shadow(radius: 10)
                    }

                    Button(action: finishSession) {
                        Image(systemName: "stop.fill")
                            .font(.title)
                            .foregroundColor(.white)
                            .frame(width: 80, height: 80)
                            .background(Color.red)
                            .clipShape(Circle())
                            .shadow(radius: 10)
                    }
                    .opacity(accumulatedTime > 0 || isSessionActive ? 1.0 : 0.5)
                    .disabled(accumulatedTime == 0 && !isSessionActive)
                }
                .padding(.bottom, 50)
            }
        }
        .onDisappear {
            timer?.invalidate()
            animationTimer?.invalidate()
        }
    }

    private func toggleSession() {
        hapticGenerator.impactOccurred()

        if isSessionActive {
            pauseSession()
        } else {
            startSession()
        }
    }

    private func startSession() {
        isSessionActive = true
        startDate = Date()

        // Start duration timer
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            if let start = startDate {
                displayDuration = accumulatedTime + Date().timeIntervalSince(start)
            }
        }

        // Start animation loop
        startBreathingAnimation()
        animationTimer = Timer.scheduledTimer(withTimeInterval: 8.0, repeats: true) { _ in
            startBreathingAnimation()
        }
    }

    private func pauseSession() {
        isSessionActive = false

        timer?.invalidate()
        animationTimer?.invalidate()

        if let start = startDate {
            accumulatedTime += Date().timeIntervalSince(start)
        }

        startDate = nil
        displayDuration = accumulatedTime

        withAnimation(.easeOut(duration: 1.0)) {
            breathScale = 1.0
        }
    }

    private func startBreathingAnimation() {
        // Inhale
        withAnimation(.easeInOut(duration: 4.0)) {
            breathScale = 1.5
        }

        // Exhale
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
            if isSessionActive {
                withAnimation(.easeInOut(duration: 4.0)) {
                    breathScale = 1.0
                }
            }
        }
    }

    private func finishSession() {
        hapticGenerator.impactOccurred()

        pauseSession()

        if accumulatedTime > 0 {
            // Save to HealthKit
            let endDate = Date()
            let startDate = endDate.addingTimeInterval(-accumulatedTime)

            HealthKitManager.shared.saveMindfulSession(startDate: startDate, endDate: endDate) { success, error in
                if success {
                    print("Successfully saved mindful session to HealthKit.")
                } else if let error = error {
                    print("Error saving mindful session: \(error.localizedDescription)")
                }
            }
        }

        presentationMode.wrappedValue.dismiss()
    }

    private func timeString(from timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
