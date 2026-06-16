import SwiftUI
import HealthKit

struct MindfulnessView: View {
    @Environment(\.presentationMode) var presentationMode

    @State private var isSessionActive = false
    @State private var startDate: Date? = nil
    @State private var accumulatedTime: TimeInterval = 0
    @State private var displayDuration: TimeInterval = 0

    @State private var timer: Timer? = nil
    @State private var animationTimer: Timer? = nil

    @State private var breathScale: CGFloat = 1.0
    @State private var isBreathingIn = false

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            VStack {
                HStack {
                    Spacer()
                    Button(action: {
                        endSession()
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.largeTitle)
                            .foregroundColor(.gray)
                            .padding()
                    }
                }

                Spacer()

                Text("Mindful Breathing")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.bottom, 20)

                ZStack {
                    Circle()
                        .fill(Theme.primary.opacity(0.2))
                        .frame(width: 200, height: 200)
                        .scaleEffect(breathScale)
                        .animation(isSessionActive ? Animation.easeInOut(duration: 4.0).repeatForever(autoreverses: true) : .default, value: breathScale)

                    Circle()
                        .fill(Theme.primary)
                        .frame(width: 100, height: 100)
                        .overlay(
                            Text(isSessionActive ? (isBreathingIn ? "Inhale" : "Exhale") : "Ready")
                                .foregroundColor(.white)
                                .fontWeight(.bold)
                        )
                }
                .padding(.vertical, 50)

                Text(timeString(time: displayDuration))
                    .font(.system(size: 60, weight: .thin, design: .monospaced))
                    .padding()

                HStack(spacing: 40) {
                    Button(action: toggleSession) {
                        Image(systemName: isSessionActive ? "pause.circle.fill" : "play.circle.fill")
                            .resizable()
                            .frame(width: 80, height: 80)
                            .foregroundColor(Theme.primary)
                    }

                    if accumulatedTime > 0 || isSessionActive {
                        Button(action: {
                            endSession()
                            presentationMode.wrappedValue.dismiss()
                        }) {
                            Image(systemName: "stop.circle.fill")
                                .resizable()
                                .frame(width: 80, height: 80)
                                .foregroundColor(.red)
                        }
                    }
                }

                Spacer()
            }
        }
        .onDisappear {
            timer?.invalidate()
            timer = nil
            animationTimer?.invalidate()
            animationTimer = nil
            isSessionActive = false
        }
    }

    private func toggleSession() {
        if isSessionActive {
            // Pause
            isSessionActive = false
            if let start = startDate {
                accumulatedTime += Date().timeIntervalSince(start)
            }
            startDate = nil
            timer?.invalidate()
            timer = nil
            animationTimer?.invalidate()
            animationTimer = nil

            // Reset animation state
            breathScale = 1.0
            isBreathingIn = false

        } else {
            // Resume/Start
            isSessionActive = true
            startDate = Date()

            timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
                if let start = startDate {
                    displayDuration = accumulatedTime + Date().timeIntervalSince(start)
                }
            }

            // Start animation logic
            isBreathingIn = true
            breathScale = 1.5

            // Simulate breathing cycle
            animationTimer = Timer.scheduledTimer(withTimeInterval: 4.0, repeats: true) { t in
                guard isSessionActive else {
                    t.invalidate()
                    return
                }
                isBreathingIn.toggle()
            }
        }
    }

    private func endSession() {
        if let start = startDate {
             accumulatedTime += Date().timeIntervalSince(start)
        }
        isSessionActive = false
        startDate = nil
        timer?.invalidate()
        timer = nil
        animationTimer?.invalidate()
        animationTimer = nil

        if accumulatedTime > 0 {
            let endDate = Date()
            let finalStartDate = endDate.addingTimeInterval(-accumulatedTime)

            HealthKitManager.shared.saveMindfulSession(startDate: finalStartDate, endDate: endDate) { success, error in
                if success {
                    print("Mindful session saved successfully")
                } else if let error = error {
                    print("Failed to save mindful session: \(error.localizedDescription)")
                }
            }
        }
        accumulatedTime = 0
        displayDuration = 0
    }

    private func timeString(time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
