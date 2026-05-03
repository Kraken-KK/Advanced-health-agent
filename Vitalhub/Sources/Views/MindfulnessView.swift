import SwiftUI

struct MindfulnessView: View {
    @Environment(\.dismiss) var dismiss

    @State private var isBreathing = false
    @State private var scale: CGFloat = 1.0
    @State private var instructionText = "Ready to start?"
    @State private var timeRemaining = 60 // 1 minute session
    @State private var timer: Timer? = nil
    @State private var isSessionActive = false
    @State private var sessionStartDate: Date? = nil

    // Breathing phases duration in seconds
    let inhaleDuration = 4.0
    let holdDuration = 4.0
    let exhaleDuration = 4.0

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            VStack(spacing: 40) {
                HStack {
                    Spacer()
                    Button(action: {
                        dismiss()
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
                    .foregroundColor(Theme.primary)

                Text(timeString(from: timeRemaining))
                    .font(.system(size: 48, weight: .semibold, design: .monospaced))
                    .foregroundColor(Theme.accent)

                Spacer()

                ZStack {
                    // Outer rings for aesthetic
                    Circle()
                        .stroke(Theme.accent.opacity(0.2), lineWidth: 4)
                        .frame(width: 250, height: 250)

                    Circle()
                        .stroke(Theme.accent.opacity(0.4), lineWidth: 2)
                        .frame(width: 200, height: 200)

                    // Main breathing circle
                    Circle()
                        .fill(Theme.accent.opacity(0.6))
                        .frame(width: 150, height: 150)
                        .scaleEffect(scale)
                        .shadow(color: Theme.accent.opacity(0.5), radius: 20, x: 0, y: 0)

                    Text(instructionText)
                        .font(.headline)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding()
                }

                Spacer()

                if !isSessionActive {
                    Button(action: startSession) {
                        Text("Start Session")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Theme.accent)
                            .cornerRadius(Theme.cornerRadius)
                    }
                    .padding(.horizontal)
                } else {
                    Button(action: stopSession) {
                        Text("End Session")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.red.opacity(0.8))
                            .cornerRadius(Theme.cornerRadius)
                    }
                    .padding(.horizontal)
                }
            }
            .modifier(GlassModifier(cornerRadius: Theme.cornerRadius, opacity: 0.8))
            .padding()
        }
        .onDisappear {
            stopSession()
        }
    }

    private func startSession() {
        isSessionActive = true
        sessionStartDate = Date()
        timeRemaining = 60
        startBreathingCycle()

        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if timeRemaining > 0 {
                timeRemaining -= 1
            } else {
                finishSession()
            }
        }
    }

    private func stopSession() {
        isSessionActive = false
        timer?.invalidate()
        timer = nil
        isBreathing = false
        scale = 1.0
        instructionText = "Session Ended"

        // Remove pending animations
        withAnimation(.linear(duration: 0.5)) {
            scale = 1.0
        }
    }

    private func finishSession() {
        stopSession()
        instructionText = "Great Job!"
        HapticsManager.shared.notification(type: .success)

        if let start = sessionStartDate {
            HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: Date()) { success, error in
                if success {
                    print("Mindful session saved successfully")
                } else if let error = error {
                    print("Error saving mindful session: \(error.localizedDescription)")
                }
            }
        }
    }

    private func startBreathingCycle() {
        guard isSessionActive else { return }

        // Inhale
        instructionText = "Inhale..."
        HapticsManager.shared.impact(style: .medium)
        withAnimation(.easeInOut(duration: inhaleDuration)) {
            scale = 1.8
        }

        // Hold
        DispatchQueue.main.asyncAfter(deadline: .now() + inhaleDuration) {
            guard self.isSessionActive else { return }
            self.instructionText = "Hold..."
            HapticsManager.shared.selectionChanged()

            // Exhale
            DispatchQueue.main.asyncAfter(deadline: .now() + self.holdDuration) {
                guard self.isSessionActive else { return }
                self.instructionText = "Exhale..."
                HapticsManager.shared.impact(style: .light)

                withAnimation(.easeInOut(duration: self.exhaleDuration)) {
                    self.scale = 1.0
                }

                // Next cycle
                DispatchQueue.main.asyncAfter(deadline: .now() + self.exhaleDuration) {
                    if self.isSessionActive && self.timeRemaining > 0 {
                        self.startBreathingCycle()
                    }
                }
            }
        }
    }

    private func timeString(from totalSeconds: Int) -> String {
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

struct MindfulnessView_Previews: PreviewProvider {
    static var previews: some View {
        MindfulnessView()
    }
}
