import SwiftUI
import HealthKit

struct MindfulnessView: View {
    @Environment(\.dismiss) var dismiss

    @State private var isActive = false
    @State private var elapsedTime: TimeInterval = 0
    @State private var startDate: Date?
    @State private var timer: Timer?
    @State private var hapticEngine = UINotificationFeedbackGenerator()

    let duration: TimeInterval = 60 // 1 minute session

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack(spacing: 40) {
                // Header
                HStack {
                    Button(action: {
                        stopSession()
                        dismiss()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    Spacer()
                    Text("Mindful Minutes")
                        .font(.headline)
                        .foregroundColor(.white)
                    Spacer()
                    Image(systemName: "brain.head.profile")
                        .font(.title)
                        .foregroundColor(.purple)
                }
                .padding()

                Spacer()

                // Breathing Animation Circle
                ZStack {
                    // Outer glow
                    Circle()
                        .fill(Theme.accent.opacity(0.2))
                        .frame(width: 250, height: 250)
                        .scaleEffect(isActive ? 1.5 : 1.0)
                        .opacity(isActive ? 0.0 : 1.0)
                        .animation(isActive ? .easeInOut(duration: 4.0).repeatForever(autoreverses: true) : .easeOut(duration: 1.0), value: isActive)

                    // Middle ring
                    Circle()
                        .fill(Theme.accent.opacity(0.4))
                        .frame(width: 200, height: 200)
                        .scaleEffect(isActive ? 1.3 : 1.0)
                        .animation(isActive ? .easeInOut(duration: 4.0).repeatForever(autoreverses: true) : .easeOut(duration: 1.0), value: isActive)

                    // Core circle
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [Theme.accent, Theme.accent.opacity(0.7)]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 150, height: 150)
                        .scaleEffect(isActive ? 1.1 : 1.0)
                        .animation(isActive ? .easeInOut(duration: 4.0).repeatForever(autoreverses: true) : .easeOut(duration: 1.0), value: isActive)
                        .shadow(color: Theme.accent.opacity(0.5), radius: 20, x: 0, y: 0)

                    Text(timeString(from: elapsedTime))
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }

                Spacer()

                // Instructions
                Text(isActive ? (Int(elapsedTime) % 8 < 4 ? "Breathe In..." : "Breathe Out...") : "Ready to relax?")
                    .font(.title2)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                    .animation(.easeInOut, value: isActive)

                // Control Button
                Button(action: {
                    hapticEngine.notificationOccurred(.success)
                    if isActive {
                        stopSession()
                    } else {
                        startSession()
                    }
                }) {
                    Text(isActive ? "Stop" : "Start Session")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(isActive ? .red : .white)
                        .padding(.vertical, 16)
                        .padding(.horizontal, 40)
                        .background(
                            Capsule()
                                .fill(isActive ? Color.white.opacity(0.2) : Theme.accent)
                        )
                        .overlay(
                            Capsule()
                                .stroke(Color.white.opacity(0.2), lineWidth: 1)
                        )
                }
                .padding(.bottom, 40)
            }
        }
        .onAppear {
            hapticEngine.prepare()
        }
        .onDisappear {
            stopSession()
        }
    }

    private func startSession() {
        isActive = true
        startDate = Date()
        elapsedTime = 0

        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            guard let start = startDate else { return }
            elapsedTime = Date().timeIntervalSince(start)
        }
    }

    private func stopSession() {
        guard isActive else { return }

        isActive = false
        timer?.invalidate()
        timer = nil

        if let start = startDate {
            let end = Date()
            let duration = end.timeIntervalSince(start)

            // Only save if session was longer than 10 seconds to avoid spam
            if duration >= 10 {
                HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: end) { success, error in
                    if let error = error {
                        print("Error saving mindful session: \(error.localizedDescription)")
                    } else {
                        print("Mindful session saved successfully!")
                    }
                }
            }
        }

        startDate = nil
    }

    private func timeString(from timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
