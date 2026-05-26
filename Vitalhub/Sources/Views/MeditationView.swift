import SwiftUI
import HealthKit

struct MeditationView: View {
    @Environment(\.dismiss) var dismiss

    @State private var isMeditating = false
    @State private var timeRemaining = 300 // 5 minutes default
    @State private var totalDuration = 300
    @State private var scale: CGFloat = 1.0
    @State private var opacity: Double = 0.5
    @State private var timer: Timer?
    @State private var startDate: Date?
    @State private var lastHapticCycle = 0

    @State private var showCompletionAlert = false
    @State private var sessionSaved = false

    private let cycleDuration: TimeInterval = 4.0 // Breathing cycle
    private let timerInterval: TimeInterval = 0.1 // Refresh rate

    var body: some View {
        NavigationView {
            ZStack {
                Theme.background.edgesIgnoringSafeArea(.all)

                VStack(spacing: 40) {
                    Spacer()

                    // Breathing Animation
                    ZStack {
                        Circle()
                            .fill(Theme.accent.opacity(opacity))
                            .frame(width: 200, height: 200)
                            .scaleEffect(scale)
                            .animation(.easeInOut(duration: cycleDuration), value: scale)

                        Circle()
                            .stroke(Theme.accent.opacity(0.8), lineWidth: 4)
                            .frame(width: 220, height: 220)
                            .scaleEffect(scale * 1.1)
                            .opacity(2.0 - scale)
                            .animation(.easeInOut(duration: cycleDuration), value: scale)

                        Text(isMeditating ? (scale > 1.2 ? "Breathe Out" : "Breathe In") : "Ready")
                            .font(.title2)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                    }
                    .frame(height: 300)

                    // Timer Display
                    Text(timeString(time: timeRemaining))
                        .font(.system(size: 60, weight: .light, design: .rounded))
                        .foregroundColor(.primary)

                    Spacer()

                    // Controls
                    Button(action: toggleMeditation) {
                        Text(isMeditating ? "Stop" : "Start")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .frame(width: 200, height: 60)
                            .background(isMeditating ? Color.red : Theme.accent)
                            .cornerRadius(30)
                            .shadow(color: (isMeditating ? Color.red : Theme.accent).opacity(0.5), radius: 10, x: 0, y: 5)
                    }
                    .padding(.bottom, 50)
                }
            }
            .navigationTitle("Meditate")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        stopMeditation()
                        dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .foregroundColor(.primary)
                            .padding(8)
                            .background(Color.gray.opacity(0.2))
                            .clipShape(Circle())
                    }
                }
            }
            .onDisappear {
                stopMeditation()
            }
            .alert(isPresented: $showCompletionAlert) {
                Alert(
                    title: Text("Session Complete"),
                    message: Text(sessionSaved ? "Your mindful session has been saved to Apple Health." : "Unable to save session to Apple Health."),
                    dismissButton: .default(Text("OK")) {
                        dismiss()
                    }
                )
            }
        }
    }

    private func toggleMeditation() {
        if isMeditating {
            finishMeditation()
        } else {
            startMeditation()
        }
    }

    private func startMeditation() {
        isMeditating = true
        startDate = Date()
        lastHapticCycle = 0
        totalDuration = timeRemaining // store initial total duration

        // Initial state for animation
        scale = 1.5
        opacity = 0.8
        triggerHaptic()

        timer = Timer.scheduledTimer(withTimeInterval: timerInterval, repeats: true) { _ in
            guard let start = startDate else { return }
            let elapsedTime = Date().timeIntervalSince(start)
            let remaining = totalDuration - Int(elapsedTime)

            if remaining <= 0 {
                timeRemaining = 0
                finishMeditation()
            } else {
                timeRemaining = remaining

                let currentCycle = Int(elapsedTime / cycleDuration)
                if currentCycle > lastHapticCycle {
                    lastHapticCycle = currentCycle
                    scale = scale == 1.0 ? 1.5 : 1.0
                    opacity = opacity == 0.5 ? 0.8 : 0.5
                    triggerHaptic()
                }
            }
        }
    }

    private func stopMeditation() {
        isMeditating = false
        timer?.invalidate()
        timer = nil
        scale = 1.0
        opacity = 0.5
        timeRemaining = 300 // Reset to default
    }

    private func finishMeditation() {
        stopMeditation()

        guard let start = startDate else { return }
        let end = Date()

        // Save to HealthKit
        HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: end) { success, _ in
            self.sessionSaved = success
            self.showCompletionAlert = true
        }
    }

    private func triggerHaptic() {
        let generator = UIImpactFeedbackGenerator(style: .soft)
        generator.impactOccurred()
    }

    private func timeString(time: Int) -> String {
        let minutes = time / 60
        let seconds = time % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
