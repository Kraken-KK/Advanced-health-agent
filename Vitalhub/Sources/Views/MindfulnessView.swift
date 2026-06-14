import SwiftUI
import HealthKit

struct MindfulnessView: View {
    @Environment(\.presentationMode) var presentationMode

    @State private var isSessionActive = false
    @State private var isPaused = false
    @State private var timer: Timer? = nil
    @State private var startDate: Date = Date()
    @State private var accumulatedTime: TimeInterval = 0
    @State private var displayDuration: TimeInterval = 0

    @State private var breathScale: CGFloat = 1.0
    @State private var isInhaling = false

    let generator = UIImpactFeedbackGenerator(style: .light)

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            VStack {
                HStack {
                    Spacer()
                    Button(action: {
                        finishSession()
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.gray)
                    }
                }
                .padding()

                Text("Mindfulness")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.top, 20)

                Text("Take a moment to breathe and focus.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                    .padding(.bottom, 40)

                Spacer()

                // Breathing Animation
                ZStack {
                    Circle()
                        .fill(Theme.accent.opacity(0.1))
                        .frame(width: 250, height: 250)
                        .scaleEffect(breathScale)

                    Circle()
                        .fill(Theme.accent.opacity(0.3))
                        .frame(width: 200, height: 200)
                        .scaleEffect(breathScale)

                    Circle()
                        .fill(Theme.accent)
                        .frame(width: 150, height: 150)
                        .scaleEffect(breathScale)

                    Text(isSessionActive ? (isInhaling ? "Breathe In" : "Breathe Out") : "Ready")
                        .font(.headline)
                        .foregroundColor(.white)
                }
                .padding()

                Spacer()

                Text(timeString(time: displayDuration))
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .padding()

                // Controls
                HStack(spacing: 30) {
                    if !isSessionActive {
                        Button(action: {
                            startSession()
                        }) {
                            Text("Start")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(width: 120, height: 50)
                                .background(Theme.accent)
                                .cornerRadius(25)
                        }
                    } else {
                        Button(action: {
                            togglePause()
                        }) {
                            Text(isPaused ? "Resume" : "Pause")
                                .font(.headline)
                                .foregroundColor(isPaused ? .white : Theme.accent)
                                .frame(width: 120, height: 50)
                                .background(isPaused ? Theme.accent : Color.clear)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 25)
                                        .stroke(Theme.accent, lineWidth: 2)
                                )
                                .cornerRadius(25)
                        }

                        Button(action: {
                            finishSession()
                        }) {
                            Text("Finish")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(width: 120, height: 50)
                                .background(Color.red)
                                .cornerRadius(25)
                        }
                    }
                }
                .padding(.bottom, 50)
            }
        }
        .onDisappear {
            timer?.invalidate()
            timer = nil
        }
    }

    private func startSession() {
        generator.impactOccurred()
        isSessionActive = true
        isPaused = false
        accumulatedTime = 0
        displayDuration = 0
        startDate = Date()

        startTimer()
        startBreathingAnimation()
    }

    private func togglePause() {
        generator.impactOccurred()
        if isPaused {
            // Resume
            startDate = Date()
            startTimer()
            isPaused = false
            startBreathingAnimation()
        } else {
            // Pause
            timer?.invalidate()
            timer = nil
            accumulatedTime += Date().timeIntervalSince(startDate)
            isPaused = true
            stopBreathingAnimation()
        }
    }

    private func finishSession() {
        generator.impactOccurred()
        if isSessionActive {
            timer?.invalidate()
            timer = nil

            if !isPaused {
                accumulatedTime += Date().timeIntervalSince(startDate)
            }

            // Save to HealthKit
            if accumulatedTime > 0 {
                let end = Date()
                let start = end.addingTimeInterval(-accumulatedTime)
                HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: end) { success, error in
                    if success {
                        print("Mindful session saved successfully.")
                    } else if let error = error {
                        print("Error saving mindful session: \(error.localizedDescription)")
                    }
                }
            }

            isSessionActive = false
            isPaused = false
            accumulatedTime = 0
            displayDuration = 0
            stopBreathingAnimation()
        }
    }

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            displayDuration = accumulatedTime + Date().timeIntervalSince(startDate)
        }
    }

    private func startBreathingAnimation() {
        isInhaling = true
        withAnimation(.easeInOut(duration: 4.0).repeatForever(autoreverses: true)) {
            breathScale = 1.5
        }

        // Timer for text update to match animation (simplistic approach)
        // A better approach would be to use a custom timeline or timer,
        // but for this example, we'll just toggle a state.
        // Since we can't easily sync state text with .repeatForever,
        // we'll leave it as a simple breathing indicator.
    }

    private func stopBreathingAnimation() {
        withAnimation(.easeOut(duration: 1.0)) {
            breathScale = 1.0
        }
    }

    private func timeString(time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

struct MindfulnessView_Previews: PreviewProvider {
    static var previews: some View {
        MindfulnessView()
    }
}
