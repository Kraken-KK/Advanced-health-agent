import SwiftUI
import HealthKit
import UIKit

struct MindfulnessView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var healthKitManager = HealthKitManager.shared

    @State private var isSessionActive = false
    @State private var isPaused = false
    @State private var displayDuration: TimeInterval = 0
    @State private var accumulatedTime: TimeInterval = 0
    @State private var startDate: Date? = nil

    @State private var breathScale: CGFloat = 1.0
    @State private var isInhaling = true

    @State private var timer: Timer? = nil
    @State private var animationTimer: Timer? = nil

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            VStack(spacing: 40) {
                HStack {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .font(.title2)
                            .foregroundColor(.primary)
                            .padding()
                            .background(Circle().fill(Color.gray.opacity(0.2)))
                    }
                    Spacer()
                }
                .padding()

                Text(statusText)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(Theme.primary)

                Spacer()

                // Animated shape
                Circle()
                    .fill(
                        RadialGradient(gradient: Gradient(colors: [Theme.accent.opacity(0.8), Theme.accent.opacity(0.2)]), center: .center, startRadius: 10, endRadius: 150)
                    )
                    .frame(width: 200, height: 200)
                    .scaleEffect(breathScale)
                    .animation(isSessionActive && !isPaused ? .easeInOut(duration: 4.0) : .default, value: breathScale)

                Spacer()

                Text(timeString(from: displayDuration))
                    .font(.system(size: 64, weight: .thin, design: .monospaced))
                    .foregroundColor(Theme.primary)

                HStack(spacing: 30) {
                    if !isSessionActive {
                        Button(action: startSession) {
                            Text("Start")
                                .font(.title3)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .frame(width: 140, height: 50)
                                .background(Theme.accent)
                                .cornerRadius(25)
                        }
                    } else {
                        Button(action: togglePause) {
                            Text(isPaused ? "Resume" : "Pause")
                                .font(.title3)
                                .fontWeight(.semibold)
                                .foregroundColor(Theme.accent)
                                .frame(width: 120, height: 50)
                                .background(Color.clear)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 25)
                                        .stroke(Theme.accent, lineWidth: 2)
                                )
                        }

                        Button(action: endSession) {
                            Text("End")
                                .font(.title3)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .frame(width: 120, height: 50)
                                .background(Color.red)
                                .cornerRadius(25)
                        }
                    }
                }
                .padding(.bottom, 40)
            }
        }
        .onDisappear {
            timer?.invalidate()
            animationTimer?.invalidate()
            isSessionActive = false
        }
    }

    private var statusText: String {
        if !isSessionActive {
            return "Ready to Meditate"
        } else if isPaused {
            return "Session Paused"
        } else {
            return isInhaling ? "Breathe In..." : "Breathe Out..."
        }
    }

    private func startSession() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        isSessionActive = true
        isPaused = false
        accumulatedTime = 0
        displayDuration = 0
        startDate = Date()

        startTimers()
    }

    private func togglePause() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        if isPaused {
            // Resuming
            startDate = Date()
            isPaused = false
            startTimers()
        } else {
            // Pausing
            if let start = startDate {
                accumulatedTime += Date().timeIntervalSince(start)
            }
            startDate = nil
            isPaused = true
            timer?.invalidate()
            animationTimer?.invalidate()
            breathScale = 1.0 // Reset baseline state variable
        }
    }

    private func endSession() {
        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()

        var totalTime = accumulatedTime
        if let start = startDate, !isPaused {
            totalTime += Date().timeIntervalSince(start)
        }

        timer?.invalidate()
        animationTimer?.invalidate()

        isSessionActive = false
        isPaused = false
        breathScale = 1.0

        if totalTime > 0 {
            let endDate = Date()
            let sessionStartDate = endDate.addingTimeInterval(-totalTime)
            healthKitManager.saveMindfulSession(startDate: sessionStartDate, endDate: endDate) { _, _ in }
        }

        displayDuration = 0
        accumulatedTime = 0
        startDate = nil
        dismiss()
    }

    private func startTimers() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            if let start = startDate {
                displayDuration = accumulatedTime + Date().timeIntervalSince(start)
            }
        }

        animationTimer?.invalidate()
        triggerBreathAnimation()
        animationTimer = Timer.scheduledTimer(withTimeInterval: 4.0, repeats: true) { _ in
            triggerBreathAnimation()
        }
    }

    private func triggerBreathAnimation() {
        guard isSessionActive && !isPaused else { return }
        breathScale = isInhaling ? 1.5 : 1.0
        isInhaling.toggle()
    }

    private func timeString(from interval: TimeInterval) -> String {
        let minutes = Int(interval) / 60
        let seconds = Int(interval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
