import SwiftUI
import HealthKit

struct MindfulnessView: View {
    @Environment(\.presentationMode) var presentationMode

    @State private var isBreathing = false
    @State private var breathScale: CGFloat = 1.0
    @State private var sessionActive = false

    @State private var startDate: Date? = nil
    @State private var accumulatedTime: TimeInterval = 0
    @State private var elapsedTime: TimeInterval = 0
    @State private var displayDuration: TimeInterval = 0

    let timer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()

    @State private var lastHapticCycle = -1

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            VStack(spacing: 40) {
                HStack {
                    Spacer()
                    Button(action: {
                        finishSession()
                    }) {
                        Image(systemName: "xmark")
                            .font(.title2)
                            .foregroundColor(.secondary)
                            .padding()
                            .background(Circle().fill(Theme.glassGradient))
                    }
                }
                .padding()

                Spacer()

                Text(sessionActive ? (isBreathing ? "Breathe In..." : "Breathe Out...") : "Ready to relax?")
                    .font(.title)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                    .animation(.easeInOut(duration: 1.0), value: isBreathing)

                ZStack {
                    Circle()
                        .fill(Theme.glassGradient)
                        .frame(width: 200, height: 200)
                        .scaleEffect(breathScale)
                        .animation(.easeInOut(duration: 4.0), value: breathScale)

                    Circle()
                        .stroke(Theme.primary.opacity(0.5), lineWidth: 2)
                        .frame(width: 220, height: 220)
                        .scaleEffect(breathScale * 1.05)
                        .animation(.easeInOut(duration: 4.0), value: breathScale)
                }
                .padding(.vertical, 50)

                Text(formatTime(time: displayDuration))
                    .font(.system(size: 40, weight: .thin, design: .rounded))
                    .foregroundColor(.primary)

                Spacer()

                Button(action: {
                    toggleSession()
                }) {
                    Text(sessionActive ? "Pause" : (accumulatedTime > 0 ? "Resume" : "Start"))
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(width: 200, height: 50)
                        .background(Theme.primary)
                        .cornerRadius(25)
                        .shadow(color: Theme.primary.opacity(0.3), radius: 10, x: 0, y: 5)
                }
                .padding(.bottom, 40)
            }
        }
        .onReceive(timer) { _ in
            if sessionActive, let start = startDate {
                elapsedTime = Date().timeIntervalSince(start)
                displayDuration = accumulatedTime + elapsedTime

                let currentCycle = Int(displayDuration / 4.0)
                if currentCycle > lastHapticCycle {
                    lastHapticCycle = currentCycle

                    isBreathing.toggle()
                    breathScale = isBreathing ? 1.5 : 1.0

                    let feedback = UINotificationFeedbackGenerator()
                    feedback.notificationOccurred(.success)
                }
            } else {
                displayDuration = accumulatedTime
            }
        }
    }

    private func toggleSession() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.prepare()
        generator.impactOccurred()

        if sessionActive {
            // Pause
            sessionActive = false
            if let start = startDate {
                accumulatedTime += Date().timeIntervalSince(start)
                elapsedTime = 0
            }
            startDate = nil

            isBreathing = false
            breathScale = 1.0
        } else {
            // Start or Resume
            sessionActive = true
            startDate = Date()
            lastHapticCycle = Int(accumulatedTime / 4.0) - 1
        }
    }

    private func finishSession() {
        if sessionActive {
            toggleSession() // pause to accumulate final time
        }

        let totalTime = accumulatedTime
        if totalTime > 5 { // Save if more than 5 seconds
            let end = Date()
            let start = end.addingTimeInterval(-totalTime)
            HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: end) { success, error in
                if let error = error {
                    print("Error saving mindful session: \(error.localizedDescription)")
                } else {
                    print("Mindful session saved successfully")
                }
            }
        }

        presentationMode.wrappedValue.dismiss()
    }

    private func formatTime(time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
