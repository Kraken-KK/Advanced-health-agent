import SwiftUI
import HealthKit

struct MindfulnessView: View {
    @Environment(\.dismiss) var dismiss

    @State private var isSessionActive = false
    @State private var isBreathingIn = false
    @State private var breathScale: CGFloat = 1.0

    @State private var accumulatedTime: TimeInterval = 0
    @State private var startDate: Date? = nil
    @State private var displayDuration: TimeInterval = 0

    @State private var sessionTimer: Timer? = nil
    @State private var animationTimer: Timer? = nil

    // Display timer for updating the UI duration text
    let displayTimer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack {
                // Header
                HStack {
                    Spacer()
                    Button(action: {
                        endSessionAndDismiss()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.gray)
                    }
                    .padding()
                }

                Spacer()

                // Duration
                Text(timeString(time: displayDuration))
                    .font(.system(size: 64, weight: .thin, design: .monospaced))
                    .foregroundColor(Theme.primary)
                    .padding(.bottom, 20)

                // Breathing Phase
                Text(isSessionActive ? (isBreathingIn ? "Breathe In" : "Breathe Out") : "Ready to start?")
                    .font(.title2)
                    .foregroundColor(.secondary)
                    .animation(.easeInOut, value: isBreathingIn)

                Spacer()

                // Breathing Animation
                ZStack {
                    Circle()
                        .fill(Theme.accent.opacity(0.2))
                        .frame(width: 200, height: 200)
                        .scaleEffect(breathScale)

                    Circle()
                        .fill(Theme.accent.opacity(0.4))
                        .frame(width: 150, height: 150)
                        .scaleEffect(breathScale * 1.1)

                    Circle()
                        .fill(Theme.accent)
                        .frame(width: 100, height: 100)
                }
                .padding(.vertical, 50)

                Spacer()

                // Controls
                Button(action: {
                    toggleSession()
                }) {
                    Text(isSessionActive ? "Pause" : (accumulatedTime == 0 && startDate == nil ? "Start" : "Resume"))
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(width: 200, height: 50)
                        .background(isSessionActive ? Color.red : Theme.accent)
                        .cornerRadius(25)
                        .shadow(radius: 5)
                }
                .padding(.bottom, 40)
            }
        }
        .onReceive(displayTimer) { _ in
            if isSessionActive, let start = startDate {
                displayDuration = accumulatedTime + Date().timeIntervalSince(start)
            }
        }
        .onDisappear {
            stopTimers()
            isSessionActive = false
            breathScale = 1.0
            displayTimer.upstream.connect().cancel()
        }
    }

    private func toggleSession() {
        if isSessionActive {
            // Pause
            isSessionActive = false
            stopTimers()
            if let start = startDate {
                accumulatedTime += Date().timeIntervalSince(start)
                startDate = nil
            }
            withAnimation(.easeInOut(duration: 1.0)) {
                breathScale = 1.0
            }
        } else {
            // Start / Resume
            isSessionActive = true
            startDate = Date()
            startTimers()
        }
    }

    private func startTimers() {
        // Breathing cycle (4 seconds in, 4 seconds out)
        isBreathingIn = true
        withAnimation(.easeInOut(duration: 4.0)) {
            breathScale = 1.5
        }

        animationTimer = Timer.scheduledTimer(withTimeInterval: 4.0, repeats: true) { _ in
            isBreathingIn.toggle()
            withAnimation(.easeInOut(duration: 4.0)) {
                breathScale = isBreathingIn ? 1.5 : 1.0
            }
        }
    }

    private func stopTimers() {
        animationTimer?.invalidate()
        animationTimer = nil
    }

    private func endSessionAndDismiss() {
        // Stop everything
        stopTimers()
        isSessionActive = false

        // Calculate final accumulated time
        if let start = startDate {
            accumulatedTime += Date().timeIntervalSince(start)
            startDate = nil
        }

        // Save to HealthKit if duration > 0
        if accumulatedTime > 0 {
            let end = Date()
            let start = end.addingTimeInterval(-accumulatedTime)

            HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: end) { success, error in
                if success {
                    print("Successfully saved mindful session to HealthKit.")
                } else {
                    print("Failed to save mindful session: \(error?.localizedDescription ?? "Unknown error")")
                }
            }
        }

        dismiss()
    }

    private func timeString(time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
