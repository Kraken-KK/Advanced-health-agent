import SwiftUI
import HealthKit

struct MindfulnessView: View {
    @Environment(\.presentationMode) var presentationMode

    // Timer states
    @State private var isActive: Bool = false
    @State private var isPaused: Bool = false
    @State private var accumulatedTime: TimeInterval = 0
    @State private var sessionStartDate: Date?
    @State private var displayDuration: TimeInterval = 0

    // Animation states
    @State private var breathScale: CGFloat = 1.0
    @State private var breathPhase: String = "Ready to Breathe"

    // Timers
    let displayTimer = Timer.publish(every: 1.0, on: .main, in: .common).autoconnect()
    let breathTimer = Timer.publish(every: 4.0, on: .main, in: .common).autoconnect()

    // Haptics
    private let impactFeedbackGenerator = UIImpactFeedbackGenerator(style: .medium)

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            VStack(spacing: 40) {
                // Header
                HStack {
                    Button(action: {
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .font(.title2)
                            .foregroundColor(.primary)
                            .padding()
                            .background(Theme.glassGradient)
                            .clipShape(Circle())
                    }
                    Spacer()
                    Text("Mindfulness")
                        .font(.title2)
                        .fontWeight(.bold)
                    Spacer()
                    // Invisible view for centering
                    Image(systemName: "xmark")
                        .font(.title2)
                        .opacity(0)
                        .padding()
                }
                .padding(.horizontal)
                .padding(.top, 20)

                Spacer()

                // Breath Animation UI
                ZStack {
                    Circle()
                        .fill(Theme.accent.opacity(0.2))
                        .frame(width: 200, height: 200)
                        .scaleEffect(breathScale)
                        .animation(.easeInOut(duration: 4.0), value: breathScale)

                    Circle()
                        .fill(Theme.accent.opacity(0.4))
                        .frame(width: 150, height: 150)
                        .scaleEffect(breathScale)
                        .animation(.easeInOut(duration: 4.0).delay(0.2), value: breathScale)

                    VStack {
                        Text(breathPhase)
                            .font(.title)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .shadow(radius: 2)

                        Text(timeString(from: displayDuration))
                            .font(.title2)
                            .monospacedDigit()
                            .foregroundColor(.white.opacity(0.9))
                    }
                }

                Spacer()

                // Controls
                HStack(spacing: 40) {
                    // Play/Pause Button
                    Button(action: toggleSession) {
                        Image(systemName: isActive && !isPaused ? "pause.fill" : "play.fill")
                            .font(.title)
                            .foregroundColor(.white)
                            .frame(width: 80, height: 80)
                            .background(Theme.accent)
                            .clipShape(Circle())
                            .shadow(radius: 5)
                    }

                    // Stop Button
                    if isActive || isPaused || accumulatedTime > 0 {
                        Button(action: stopSession) {
                            Image(systemName: "stop.fill")
                                .font(.title2)
                                .foregroundColor(.white)
                                .frame(width: 60, height: 60)
                                .background(Color.red)
                                .clipShape(Circle())
                                .shadow(radius: 5)
                        }
                    }
                }
                .padding(.bottom, 50)
            }
        }
        .onAppear {
            impactFeedbackGenerator.prepare()
        }
        .onReceive(displayTimer) { _ in
            if isActive && !isPaused, let start = sessionStartDate {
                displayDuration = accumulatedTime + Date().timeIntervalSince(start)
            }
        }
        .onReceive(breathTimer) { _ in
            if isActive && !isPaused {
                if breathPhase == "Inhale" || breathPhase == "Ready to Breathe" {
                    breathPhase = "Exhale"
                    breathScale = 1.0
                } else {
                    breathPhase = "Inhale"
                    breathScale = 1.5
                }
            }
        }
    }

    private func toggleSession() {
        impactFeedbackGenerator.impactOccurred()

        if isActive && !isPaused {
            // Pause
            isPaused = true
            if let start = sessionStartDate {
                accumulatedTime += Date().timeIntervalSince(start)
            }
            sessionStartDate = nil
            breathPhase = "Paused"
            breathScale = 1.0 // Reset baseline for resume
        } else {
            // Start or Resume
            isActive = true
            isPaused = false
            sessionStartDate = Date()

            // Kickstart animation
            if breathPhase != "Inhale" {
                breathPhase = "Inhale"
                breathScale = 1.5
            }
        }
    }

    private func stopSession() {
        impactFeedbackGenerator.impactOccurred(intensity: 1.0)

        // Finalize time
        if isActive && !isPaused, let start = sessionStartDate {
            accumulatedTime += Date().timeIntervalSince(start)
        }

        isActive = false
        isPaused = false
        sessionStartDate = nil
        breathPhase = "Finished"
        breathScale = 1.0

        // Save to HealthKit if duration > 0
        if accumulatedTime > 0 {
            let totalDuration = accumulatedTime
            let endDate = Date()
            let startDate = endDate.addingTimeInterval(-totalDuration)

            HealthKitManager.shared.saveMindfulSession(startDate: startDate, endDate: endDate) { success, error in
                if success {
                    print("Mindful session saved successfully.")
                } else {
                    print("Error saving mindful session: \(String(describing: error))")
                }
                // Dismiss after saving
                presentationMode.wrappedValue.dismiss()
            }
        } else {
            presentationMode.wrappedValue.dismiss()
        }
    }

    private func timeString(from timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
