import SwiftUI
import HealthKit

struct MindfulnessView: View {
    @Environment(\.presentationMode) var presentationMode

    @State private var isActive = false
    @State private var isPaused = false
    @State private var breathScale: CGFloat = 1.0
    @State private var sessionDuration: TimeInterval = 0
    @State private var activeDuration: TimeInterval = 0
    @State private var lastTimerFire: Date?

    @State private var timer: Timer?
    @State private var hapticGenerator = UIImpactFeedbackGenerator(style: .soft)

    let breathingCycleDuration: TimeInterval = 4.0 // 4 seconds in, 4 seconds out

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            VStack(spacing: 40) {
                // Header
                HStack {
                    Button(action: {
                        endSession()
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    Spacer()
                    Text("Mindfulness")
                        .font(.headline)
                        .foregroundColor(.white)
                    Spacer()
                    // Invisible placeholder to center the title
                    Image(systemName: "xmark.circle.fill")
                        .font(.title)
                        .opacity(0)
                }
                .padding()

                Spacer()

                // Breathing Animation
                ZStack {
                    Circle()
                        .fill(Theme.glassGradient)
                        .frame(width: 200, height: 200)
                        .scaleEffect(breathScale)

                    Circle()
                        .stroke(Color.white.opacity(0.3), lineWidth: 2)
                        .frame(width: 220, height: 220)
                        .scaleEffect(breathScale * 1.1)
                        .opacity(isActive && !isPaused ? 0.5 : 0)

                    Text(isActive && !isPaused ? (breathScale > 1.2 ? "Breathe Out" : "Breathe In") : (isPaused ? "Paused" : "Ready"))
                        .font(.title2)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                }
                .padding()

                Spacer()

                // Session Timer
                VStack(spacing: 10) {
                    Text(timeString(time: activeDuration))
                        .font(.system(size: 48, weight: .light, design: .monospaced))
                        .foregroundColor(.white)

                    Text("Session Time")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.6))
                }

                // Controls
                HStack(spacing: 30) {
                    if !isActive {
                        Button(action: {
                            startSession()
                        }) {
                            Text("Start")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(width: 120, height: 50)
                                .background(Color.purple)
                                .cornerRadius(25)
                        }
                    } else {
                        Button(action: {
                            togglePause()
                        }) {
                            Image(systemName: isPaused ? "play.fill" : "pause.fill")
                                .font(.title2)
                                .foregroundColor(.white)
                                .frame(width: 60, height: 60)
                                .background(Color.white.opacity(0.2))
                                .clipShape(Circle())
                        }

                        Button(action: {
                            endSession()
                        }) {
                            Text("End")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(width: 120, height: 50)
                                .background(Color.red.opacity(0.8))
                                .cornerRadius(25)
                        }
                    }
                }
                .padding(.bottom, 40)
            }
        }
        .onDisappear {
            timer?.invalidate()
        }
    }

    private func startSession() {
        isActive = true
        isPaused = false
        lastTimerFire = Date()
        hapticGenerator.prepare()

        startBreathingCycle()

        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            guard !isPaused, let lastFire = lastTimerFire else { return }
            let now = Date()
            activeDuration += now.timeIntervalSince(lastFire)
            lastTimerFire = now
        }
    }

    private func togglePause() {
        isPaused.toggle()
        if isPaused {
            // Reset to baseline for smooth resume
            breathScale = 1.0
            lastTimerFire = nil
        } else {
            lastTimerFire = Date()
            startBreathingCycle()
        }
    }

    private func endSession() {
        timer?.invalidate()
        timer = nil
        isActive = false
        isPaused = false
        breathScale = 1.0

        // Save to HealthKit if duration > 1 minute
        if activeDuration > 60 {
            let endDate = Date()
            let startDate = endDate.addingTimeInterval(-activeDuration)
            HealthKitManager.shared.saveMindfulSession(startDate: startDate, endDate: endDate) { success, error in
                if success {
                    print("Successfully saved mindful session to HealthKit.")
                } else {
                    print("Failed to save mindful session: \(error?.localizedDescription ?? "Unknown error")")
                }
            }
        }

        activeDuration = 0
    }

    private func startBreathingCycle() {
        guard isActive && !isPaused else { return }

        // Trigger haptic at start of cycle
        hapticGenerator.impactOccurred()

        withAnimation(.easeInOut(duration: breathingCycleDuration)) {
            breathScale = 1.5
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + breathingCycleDuration) {
            guard self.isActive && !self.isPaused else { return }

            // Trigger haptic at peak of breath
            self.hapticGenerator.impactOccurred()

            withAnimation(.easeInOut(duration: self.breathingCycleDuration)) {
                self.breathScale = 1.0
            }

            // Loop the cycle
            DispatchQueue.main.asyncAfter(deadline: .now() + self.breathingCycleDuration) {
                self.startBreathingCycle()
            }
        }
    }

    private func timeString(time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
