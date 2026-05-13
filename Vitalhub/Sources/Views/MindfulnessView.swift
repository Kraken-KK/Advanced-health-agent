import SwiftUI
import UIKit

struct MindfulnessView: View {
    @Environment(\.dismiss) var dismiss
    @State private var isBreathing = false
    @State private var breathIn = false
    @State private var scale: CGFloat = 1.0
    @State private var timeRemaining = 300 // 5 minutes default
    @State private var timer: Timer?
    @State private var sessionStartDate: Date?

    let duration = 300

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack {
                // Header
                HStack {
                    Button(action: {
                        endSession()
                    }) {
                        Image(systemName: "xmark")
                            .font(.title2)
                            .foregroundColor(.gray)
                    }
                    Spacer()
                    Text("Mindfulness")
                        .font(.headline)
                    Spacer()
                    Button(action: {}) {
                        Image(systemName: "ellipsis")
                            .font(.title2)
                            .foregroundColor(.gray)
                    }
                }
                .padding()

                Spacer()

                // Breathing Animation
                ZStack {
                    ForEach(0..<3) { i in
                        Circle()
                            .fill(Color.purple.opacity(0.2))
                            .frame(width: 200, height: 200)
                            .scaleEffect(isBreathing ? (breathIn ? 1.5 + CGFloat(i) * 0.2 : 1.0 + CGFloat(i) * 0.1) : 1.0)
                            .animation(.easeInOut(duration: 4.0).delay(Double(i) * 0.2), value: breathIn)
                    }

                    Circle()
                        .fill(Color.purple.opacity(0.8))
                        .frame(width: 200, height: 200)
                        .scaleEffect(isBreathing ? (breathIn ? 1.5 : 1.0) : 1.0)
                        .animation(.easeInOut(duration: 4.0), value: breathIn)
                        .overlay(
                            Text(isBreathing ? (breathIn ? "Breathe In" : "Breathe Out") : "Start")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                        )
                }
                .onTapGesture {
                    if !isBreathing {
                        startSession()
                    }
                }

                Spacer()

                // Timer
                if isBreathing {
                    Text("\(timeRemaining / 60):\(String(format: "%02d", timeRemaining % 60))")
                        .font(.system(size: 48, weight: .thin, design: .monospaced))
                        .foregroundColor(.primary)
                } else {
                    Text("5:00")
                        .font(.system(size: 48, weight: .thin, design: .monospaced))
                        .foregroundColor(.gray)
                }

                Spacer()
            }
        }
        .onDisappear {
            endSession()
        }
    }

    private func startSession() {
        isBreathing = true
        sessionStartDate = Date()
        breathCycle()

        // Main Session Timer
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if timeRemaining > 0 {
                timeRemaining -= 1
            } else {
                endSession()
            }
        }
    }

    private func breathCycle() {
        guard isBreathing else { return }

        // Inhale
        breathIn = true
        UIImpactFeedbackGenerator(style: .light).impactOccurred()

        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
            guard self.isBreathing else { return }

            // Exhale
            self.breathIn = false
            UIImpactFeedbackGenerator(style: .light).impactOccurred()

            DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
                guard self.isBreathing else { return }
                self.breathCycle() // Loop
            }
        }
    }

    private func endSession() {
        isBreathing = false
        breathIn = false
        timer?.invalidate()
        timer = nil

        if let start = sessionStartDate {
            let end = Date()
            if end.timeIntervalSince(start) > 10 { // Only save if more than 10 seconds
                HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: end) { success, error in
                    if success {
                        print("Mindful session saved successfully.")
                    } else if let error = error {
                        print("Failed to save mindful session: \(error.localizedDescription)")
                    }
                }
            }
            sessionStartDate = nil
        }
        dismiss()
    }
}
