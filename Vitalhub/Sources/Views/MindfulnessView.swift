import SwiftUI

struct MindfulnessView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var healthKitManager = HealthKitManager.shared

    @State private var isBreathing = false
    @State private var animate = false
    @State private var breathingText = "Ready to relax?"
    @State private var sessionStartTime: Date?
    @State private var elapsedTime: TimeInterval = 0
    @State private var timer: Timer?

    // Total desired session length (e.g. 1 minute for demo)
    private let sessionDuration: TimeInterval = 60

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
                        Image(systemName: "xmark")
                            .font(.title2)
                            .foregroundColor(.primary)
                            .padding()
                            .background(Circle().fill(Color.white.opacity(0.2)))
                    }
                    Spacer()
                    Text("Mindfulness")
                        .font(.title2)
                        .fontWeight(.bold)
                    Spacer()
                    // Placeholder for balance
                    Circle().fill(Color.clear).frame(width: 50, height: 50)
                }
                .padding(.horizontal)

                Spacer()

                // Breathing Circle Animation
                ZStack {
                    Circle()
                        .fill(LinearGradient(gradient: Gradient(colors: [Color.purple.opacity(0.5), Color.blue.opacity(0.5)]), startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 250, height: 250)
                        .scaleEffect(animate ? 1.2 : 0.8)
                        .animation(.easeInOut(duration: 4).repeatForever(autoreverses: true), value: animate)

                    Circle()
                        .fill(Theme.glassGradient)
                        .frame(width: 200, height: 200)
                        .scaleEffect(animate ? 1.1 : 0.9)
                        .animation(.easeInOut(duration: 4).repeatForever(autoreverses: true).delay(0.5), value: animate)
                        .overlay(
                            Text(breathingText)
                                .font(.title)
                                .fontWeight(.medium)
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)
                                .padding()
                        )
                }

                Spacer()

                // Progress and Controls
                VStack(spacing: 20) {
                    Text(timeString(from: elapsedTime))
                        .font(.system(size: 40, weight: .light, design: .monospaced))

                    Button(action: {
                        if isBreathing {
                            stopSession()
                        } else {
                            startSession()
                        }
                    }) {
                        Text(isBreathing ? "End Session" : "Start Session")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(isBreathing ? Color.red.opacity(0.8) : Color.purple)
                            .cornerRadius(15)
                    }
                    .padding(.horizontal, 40)
                }
                .padding(.bottom, 40)
            }
        }
        .onDisappear {
            stopSession()
        }
    }

    private func startSession() {
        isBreathing = true
        animate = true
        sessionStartTime = Date()
        elapsedTime = 0
        breathingText = "Breathe In..."

        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            guard let start = sessionStartTime else { return }
            let currentElapsed = Date().timeIntervalSince(start)
            elapsedTime = currentElapsed

            // Sync text with the 4-second animation cycle
            let cycleTime = Int(currentElapsed) % 8
            if cycleTime < 4 {
                breathingText = "Breathe In..."
            } else {
                breathingText = "Breathe Out..."
            }
        }
    }

    private func stopSession() {
        if isBreathing {
            isBreathing = false
            animate = false
            timer?.invalidate()
            timer = nil
            breathingText = "Session Ended"

            if elapsedTime > 10 { // Only save if more than 10 seconds
                saveSession()
            }
        }
    }

    private func saveSession() {
        healthKitManager.saveMindfulnessSession(duration: elapsedTime) { success, error in
            if success {
                print("Mindfulness session saved successfully")
            } else {
                print("Failed to save mindfulness session: \(error?.localizedDescription ?? "Unknown")")
            }
        }
    }

    private func timeString(from time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
