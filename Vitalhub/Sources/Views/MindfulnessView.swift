import SwiftUI
import UIKit
import HealthKit

struct MindfulnessView: View {
    @Environment(\.dismiss) var dismiss

    // Session State
    @State private var isSessionActive = false
    @State private var sessionStartDate: Date? = nil
    @State private var accumulatedTime: TimeInterval = 0
    @State private var displayDuration: TimeInterval = 0

    // Animation State
    @State private var isBreathingIn = false
    @State private var breathScale: CGFloat = 1.0

    // Timers
    @State private var timer: Timer? = nil
    @State private var animationTimer: Timer? = nil

    private let healthKitManager = HealthKitManager.shared

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            VStack {
                // Header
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

                Spacer()

                // Breathing Animation Area
                ZStack {
                    Circle()
                        .fill(Theme.glassGradient)
                        .frame(width: 150, height: 150)
                        .scaleEffect(breathScale)
                        .animation(.easeInOut(duration: 4.0), value: breathScale)
                        .blur(radius: 5)

                    Circle()
                        .fill(Theme.accent.opacity(0.3))
                        .frame(width: 130, height: 130)
                        .scaleEffect(breathScale)
                        .animation(.easeInOut(duration: 4.0).delay(0.2), value: breathScale)

                    VStack {
                        Text(isSessionActive ? (isBreathingIn ? "Breathe In" : "Breathe Out") : "Ready")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                            .animation(.easeInOut, value: isBreathingIn)

                        Text(timeString(from: displayDuration))
                            .font(.largeTitle)
                            .fontWeight(.light)
                            .foregroundColor(.secondary)
                    }
                }
                .frame(height: 300)

                Spacer()

                // Controls
                HStack(spacing: 40) {
                    Button(action: toggleSession) {
                        Text(isSessionActive ? "Pause" : "Start")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.vertical, 15)
                            .padding(.horizontal, 40)
                            .background(isSessionActive ? Color.orange : Theme.primary)
                            .cornerRadius(25)
                            .shadow(radius: 5)
                    }

                    if accumulatedTime > 0 || isSessionActive {
                        Button(action: endSession) {
                            Text("End")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding(.vertical, 15)
                                .padding(.horizontal, 40)
                                .background(Color.red)
                                .cornerRadius(25)
                                .shadow(radius: 5)
                        }
                    }
                }
                .padding(.bottom, 50)
            }
        }
        .onDisappear {
            timer?.invalidate()
            animationTimer?.invalidate()
            isSessionActive = false
        }
    }

    private func toggleSession() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.prepare()
        generator.impactOccurred()

        if isSessionActive {
            // Pause
            isSessionActive = false
            timer?.invalidate()
            animationTimer?.invalidate()

            if let start = sessionStartDate {
                accumulatedTime += Date().timeIntervalSince(start)
            }
            sessionStartDate = nil

            // Reset animation
            isBreathingIn = false
            breathScale = 1.0

        } else {
            // Start / Resume
            isSessionActive = true
            sessionStartDate = Date()

            // Start breath in immediately
            isBreathingIn = true
            breathScale = 1.5

            timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
                if let start = sessionStartDate {
                    displayDuration = accumulatedTime + Date().timeIntervalSince(start)
                }
            }

            // 8 second cycle (4s in, 4s out)
            animationTimer = Timer.scheduledTimer(withTimeInterval: 4.0, repeats: true) { _ in
                isBreathingIn.toggle()
                breathScale = isBreathingIn ? 1.5 : 1.0
            }
        }
    }

    private func endSession() {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.success)

        isSessionActive = false
        timer?.invalidate()
        animationTimer?.invalidate()

        if let start = sessionStartDate {
            accumulatedTime += Date().timeIntervalSince(start)
        }
        sessionStartDate = nil

        let totalDuration = accumulatedTime

        // Save to HealthKit if duration > 0
        if totalDuration > 0 {
            let endDate = Date()
            let startDate = endDate.addingTimeInterval(-totalDuration)
            healthKitManager.saveMindfulSession(startDate: startDate, endDate: endDate) { success, error in
                if success {
                    print("Successfully saved mindful session to HealthKit.")
                } else {
                    print("Failed to save mindful session: \(error?.localizedDescription ?? "Unknown")")
                }
            }
        }

        // Reset state
        accumulatedTime = 0
        displayDuration = 0
        isBreathingIn = false
        breathScale = 1.0
        dismiss()
    }

    private func timeString(from timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
