import SwiftUI

struct MindfulnessView: View {
    @Environment(\.dismiss) var dismiss
    @State private var isBreathing = false
    @State private var sessionActive = false
    @State private var timeRemaining = 300 // 5 minutes default
    @State private var startDate: Date?
    @State private var timer: Timer?
    @State private var breathText = "Breathe In"

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack {
                HStack {
                    Button(action: {
                        stopSession()
                        dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .font(.title3)
                            .foregroundColor(.secondary)
                            .padding()
                            .background(Circle().fill(Color.white.opacity(0.1)))
                    }
                    Spacer()
                }
                .padding()

                Spacer()

                Text(breathText)
                    .font(.largeTitle)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                    .opacity(sessionActive ? 1 : 0.5)
                    .animation(.easeInOut(duration: 1.0), value: breathText)

                ZStack {
                    Circle()
                        .fill(Color.purple.opacity(0.2))
                        .frame(width: 250, height: 250)
                        .scaleEffect(isBreathing ? 1.5 : 0.8)

                    Circle()
                        .fill(Color.purple.opacity(0.5))
                        .frame(width: 150, height: 150)
                        .scaleEffect(isBreathing ? 1.2 : 0.8)

                    Circle()
                        .fill(Color.purple)
                        .frame(width: 50, height: 50)
                }
                .padding(.vertical, 80)

                Text(timeString(from: timeRemaining))
                    .font(.system(size: 48, weight: .light, design: .rounded))
                    .foregroundColor(.white)
                    .padding()

                Button(action: {
                    if sessionActive {
                        stopSession()
                    } else {
                        startSession()
                    }
                }) {
                    Text(sessionActive ? "End Session" : "Start Session")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.vertical, 16)
                        .padding(.horizontal, 40)
                        .background(Color.purple)
                        .clipShape(Capsule())
                }
                .padding(.bottom, 50)

                Spacer()
            }
        }
        .onDisappear {
            if sessionActive {
                stopSession()
            }
        }
    }

    private func startSession() {
        sessionActive = true
        startDate = Date()
        startBreathingCycle()

        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            guard let start = startDate else { return }
            let elapsed = Date().timeIntervalSince(start)
            let remaining = max(300 - Int(elapsed), 0)

            if remaining == 0 {
                stopSession()
            } else {
                timeRemaining = remaining
                updateBreathText(elapsed: Int(elapsed))
            }
        }
    }

    private func stopSession() {
        timer?.invalidate()
        timer = nil

        if let start = startDate, sessionActive {
            let duration = Date().timeIntervalSince(start)
            if duration > 10 { // Only save if longer than 10 seconds
                HealthKitManager.shared.saveMindfulnessSession(duration: duration) { _, _ in }
            }
        }

        sessionActive = false
        isBreathing = false
        breathText = "Ready"
        startDate = nil
    }

    private func startBreathingCycle() {
        withAnimation(.easeInOut(duration: 4.0).repeatForever(autoreverses: true)) {
            isBreathing = true
        }
    }

    private func updateBreathText(elapsed: Int) {
        // 4 seconds in, 4 seconds out
        let cycle = elapsed % 8
        if cycle < 4 {
            breathText = "Breathe In"
        } else {
            breathText = "Breathe Out"
        }
    }

    private func timeString(from totalSeconds: Int) -> String {
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
