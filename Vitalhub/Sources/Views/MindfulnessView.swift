import SwiftUI

struct MindfulnessView: View {
    @Environment(\.presentationMode) var presentationMode

    // Core state
    @State private var isMeditating = false
    @State private var breathScale: CGFloat = 1.0
    @State private var breathText = "Breathe In"

    // Timer & Duration tracking
    @State private var displayDuration: TimeInterval = 0
    @State private var accumulatedTime: TimeInterval = 0
    @State private var sessionStartDate: Date? = nil
    @State private var lastResumeDate: Date? = nil

    // Timer properties dynamically handled to sync properly with session logic
    @State private var timer: Timer? = nil
    @State private var displayTimer: Timer? = nil

    var body: some View {
        ZStack {
            Theme.background
                .edgesIgnoringSafeArea(.all)

            VStack {
                // Header
                HStack {
                    Button(action: {
                        endSession(save: false)
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    Spacer()
                }
                .padding()

                Spacer()

                // Breathing Circle
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(gradient: Gradient(colors: [Color.purple.opacity(0.3), Color.blue.opacity(0.3)]), startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .frame(width: 250, height: 250)
                        .scaleEffect(breathScale)

                    Circle()
                        .stroke(Color.white.opacity(0.5), lineWidth: 2)
                        .frame(width: 250, height: 250)
                        .scaleEffect(breathScale)

                    Text(isMeditating ? breathText : "Ready")
                        .font(.title)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                }

                Spacer()

                // Duration Display
                Text(timeString(from: displayDuration))
                    .font(.system(size: 48, weight: .light, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.bottom, 20)

                // Controls
                HStack(spacing: 40) {
                    Button(action: toggleSession) {
                        Image(systemName: isMeditating ? "pause.circle.fill" : "play.circle.fill")
                            .font(.system(size: 64))
                            .foregroundColor(.white)
                            .glassEffect()
                            .clipShape(Circle())
                    }

                    if accumulatedTime > 0 || isMeditating {
                        Button(action: {
                            endSession(save: true)
                        }) {
                            Text("Finish")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding(.horizontal, 24)
                                .padding(.vertical, 12)
                                .background(Color.green.opacity(0.8))
                                .cornerRadius(20)
                        }
                    }
                }
                .padding(.bottom, 50)
            }
        }
        .onDisappear {
            stopTimers()
        }
    }

    // MARK: - Logic

    private func toggleSession() {
        if isMeditating {
            // Pause
            isMeditating = false
            stopTimers()

            // Append current segment to accumulated time
            if let resumeDate = lastResumeDate {
                accumulatedTime += Date().timeIntervalSince(resumeDate)
            }

            // Explicitly reset base line animation scaling
            breathScale = 1.0
            breathText = "Paused"
        } else {
            // Resume or Start
            isMeditating = true
            let now = Date()

            if sessionStartDate == nil {
                sessionStartDate = now
            }
            lastResumeDate = now

            // Start the breathing cycle visually immediately
            breathText = "Breathe In"
            withAnimation(.easeInOut(duration: 4)) {
                breathScale = 1.5
            }
            startTimers()
        }
    }

    private func startTimers() {
        // Breath animation loop
        timer = Timer.scheduledTimer(withTimeInterval: 4, repeats: true) { _ in
            guard isMeditating else { return }
            if breathText == "Breathe In" {
                breathText = "Breathe Out"
                withAnimation(.easeInOut(duration: 4)) {
                    breathScale = 1.0
                }
            } else {
                breathText = "Breathe In"
                withAnimation(.easeInOut(duration: 4)) {
                    breathScale = 1.5
                }
            }
        }

        // Display duration loop
        displayTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            guard isMeditating, let resumeDate = lastResumeDate else { return }
            let currentSegmentDuration = Date().timeIntervalSince(resumeDate)
            displayDuration = accumulatedTime + currentSegmentDuration
        }
    }

    private func stopTimers() {
        timer?.invalidate()
        timer = nil
        displayTimer?.invalidate()
        displayTimer = nil
    }

    private func endSession(save: Bool) {
        // Pause first if it was actively running
        if isMeditating {
            toggleSession()
        }

        if save, let start = sessionStartDate, accumulatedTime > 0 {
            // Add total offset to end time
            let end = start.addingTimeInterval(accumulatedTime)

            HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: end) { success, error in
                if success {
                    print("Successfully saved mindful session to HealthKit")
                } else if let error = error {
                    print("Failed to save mindful session: \(error.localizedDescription)")
                }
            }
        }

        presentationMode.wrappedValue.dismiss()
    }

    private func timeString(from interval: TimeInterval) -> String {
        let minutes = Int(interval) / 60
        let seconds = Int(interval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

// Preview wrapper (mock for previewing)
struct MindfulnessView_Previews: PreviewProvider {
    static var previews: some View {
        MindfulnessView()
    }
}
