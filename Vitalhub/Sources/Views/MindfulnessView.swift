import SwiftUI

struct MindfulnessView: View {
    @State private var isBreathing = false
    @State private var sessionActive = false
    @State private var startDate: Date? = nil
    @State private var elapsedTime: TimeInterval = 0
    @State private var timer: Timer? = nil

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack(spacing: 50) {
                Text("Mindful Breathing")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)

                ZStack {
                    ForEach(0..<3) { index in
                        Circle()
                            .stroke(Theme.accent.opacity(0.3), lineWidth: 4)
                            .frame(width: 150 + CGFloat(index * 50), height: 150 + CGFloat(index * 50))
                            .scaleEffect(isBreathing ? 1.5 : 1.0)
                            .opacity(isBreathing ? 0.5 : 0.8)
                    }

                    Circle()
                        .fill(Theme.glassGradient)
                        .frame(width: 150, height: 150)
                        .modifier(GlassModifier(cornerRadius: 75, opacity: 0.8))
                        .overlay(
                            Text(sessionActive ? (Int(elapsedTime) % 8 < 4 ? "Breathe In" : "Breathe Out") : "Ready")
                                .font(.headline)
                                .foregroundColor(.primary)
                        )
                }
                .animation(.easeInOut(duration: 4).repeatForever(autoreverses: true), value: isBreathing)
                .padding(.vertical, 40)

                VStack(spacing: 10) {
                    Text(timeString(time: elapsedTime))
                        .font(.system(size: 48, weight: .thin, design: .monospaced))
                        .foregroundColor(.primary)

                    Text("Session Time")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Button(action: toggleSession) {
                    Text(sessionActive ? "End Session" : "Start Session")
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Theme.glassGradient)
                        .cornerRadius(Theme.cornerRadius)
                        .modifier(GlassModifier())
                }
                .padding(.horizontal, 40)
            }
        }
        .onDisappear {
            if sessionActive {
                endSession()
            }
        }
    }

    private func toggleSession() {
        HapticsManager.shared.impact(style: .light)

        if sessionActive {
            endSession()
        } else {
            startSession()
        }
    }

    private func startSession() {
        sessionActive = true
        isBreathing = true
        startDate = Date()
        elapsedTime = 0

        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if let start = startDate {
                elapsedTime = Date().timeIntervalSince(start)
            }
        }
    }

    private func endSession() {
        sessionActive = false
        isBreathing = false
        timer?.invalidate()
        timer = nil

        if let start = startDate, elapsedTime > 0 {
            HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: Date()) { success, error in
                if success {
                    print("Successfully saved mindful session to HealthKit")
                } else if let error = error {
                    print("Error saving mindful session: \(error.localizedDescription)")
                }
            }
        }
        startDate = nil
    }

    private func timeString(time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
