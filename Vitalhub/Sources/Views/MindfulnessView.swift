import SwiftUI

struct MindfulnessView: View {
    @Environment(\.dismiss) var dismiss
    @State private var isActive = false
    @State private var timeRemaining = 60 // 1 minute default
    @State private var timer: Timer? = nil
    @State private var scale: CGFloat = 1.0
    @State private var instructionText = "Breathe In"

    let healthKitManager = HealthKitManager.shared
    @State private var startDate: Date? = nil

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack(spacing: 40) {
                HStack {
                    Button(action: {
                        stopSession()
                        dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .font(.title2)
                            .foregroundColor(.primary)
                    }
                    Spacer()
                    Text("Mindfulness")
                        .font(.title2)
                        .fontWeight(.bold)
                    Spacer()
                    // Balance header
                    Image(systemName: "xmark")
                        .font(.title2)
                        .foregroundColor(.clear)
                }
                .padding()

                Spacer()

                ZStack {
                    // Breathing Circle
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.purple.opacity(0.6), Color.blue.opacity(0.6)]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 200, height: 200)
                        .scaleEffect(scale)
                        .animation(isActive ? .easeInOut(duration: 4.0) : .easeOut(duration: 1.0), value: scale)

                    Text(instructionText)
                        .font(.title)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                }
                .glassEffect(cornerRadius: 150, opacity: 0.2)

                Spacer()

                Text(timeString(time: timeRemaining))
                    .font(.system(size: 64, weight: .thin, design: .monospaced))
                    .foregroundColor(.primary)

                Button(action: {
                    if isActive {
                        stopSession()
                    } else {
                        startSession()
                    }
                }) {
                    Text(isActive ? "Stop" : "Start")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(isActive ? Color.red : Theme.accent)
                        .cornerRadius(15)
                }
                .padding(.horizontal)
                .padding(.bottom, 40)
            }
        }
        .onDisappear {
            stopSession()
        }
    }

    private func startSession() {
        isActive = true
        startDate = Date()
        timeRemaining = 60
        triggerBreathingCycle()

        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if timeRemaining > 0 {
                timeRemaining -= 1
            } else {
                completeSession()
            }
        }
    }

    private func stopSession() {
        isActive = false
        timer?.invalidate()
        timer = nil
        scale = 1.0
        instructionText = "Ready"
    }

    private func completeSession() {
        stopSession()
        HapticsManager.shared.triggerImpact(style: .heavy)

        if let start = startDate {
            let end = Date()
            healthKitManager.saveMindfulSession(startDate: start, endDate: end) { success, error in
                if success {
                    print("Successfully saved mindful session")
                } else if let error = error {
                    print("Failed to save mindful session: \(error.localizedDescription)")
                }
            }
        }
    }

    private func triggerBreathingCycle() {
        guard isActive else { return }

        // Breathe In
        instructionText = "Breathe In"
        scale = 1.5
        HapticsManager.shared.triggerImpact(style: .light)

        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
            guard self.isActive else { return }

            // Breathe Out
            self.instructionText = "Breathe Out"
            self.scale = 1.0
            HapticsManager.shared.triggerImpact(style: .medium)

            DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
                self.triggerBreathingCycle()
            }
        }
    }

    private func timeString(time: Int) -> String {
        let minutes = time / 60
        let seconds = time % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
