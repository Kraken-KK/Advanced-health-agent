import SwiftUI

struct MindfulnessView: View {
    @Environment(\.presentationMode) var presentationMode

    @State private var isBreathing = false
    @State private var breathScale: CGFloat = 1.0
    @State private var accumulatedDuration: TimeInterval = 0
    @State private var sessionStartDate: Date?
    @State private var timer: Timer?
    @State private var isSessionActive = false

    let breathDuration: Double = 4.0 // 4 seconds in, 4 seconds out

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            VStack(spacing: 40) {
                // Header
                HStack {
                    Spacer()
                    Button(action: {
                        finishSession()
                    }) {
                        Text("Done")
                            .fontWeight(.bold)
                            .foregroundColor(.purple)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(Color.white.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 15))
                    }
                }
                .padding()

                Spacer()

                // Breathing Animation
                ZStack {
                    Circle()
                        .fill(Theme.glassGradient)
                        .frame(width: 200, height: 200)
                        .scaleEffect(breathScale)
                        .opacity(0.6)
                        .animation(isSessionActive ? .easeInOut(duration: breathDuration) : .easeOut(duration: 1.0), value: breathScale)

                    Circle()
                        .stroke(Color.purple.opacity(0.5), lineWidth: 4)
                        .frame(width: 220, height: 220)
                        .scaleEffect(breathScale)
                        .animation(isSessionActive ? .easeInOut(duration: breathDuration) : .easeOut(duration: 1.0), value: breathScale)

                    Text(isSessionActive ? (isBreathing ? "Breathe In" : "Breathe Out") : "Ready")
                        .font(.title)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                }

                Spacer()

                // Controls
                VStack(spacing: 20) {
                    Text(timeString(from: currentSessionDuration))
                        .font(.system(size: 40, weight: .thin, design: .monospaced))

                    Button(action: {
                        toggleSession()
                    }) {
                        HStack {
                            Image(systemName: isSessionActive ? "pause.fill" : "play.fill")
                            Text(isSessionActive ? "Pause" : "Start")
                        }
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 40)
                        .padding(.vertical, 15)
                        .background(Color.purple)
                        .clipShape(RoundedRectangle(cornerRadius: 30))
                        .shadow(color: Color.purple.opacity(0.4), radius: 10, x: 0, y: 5)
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

    private var currentSessionDuration: TimeInterval {
        if let start = sessionStartDate {
            return accumulatedDuration + Date().timeIntervalSince(start)
        }
        return accumulatedDuration
    }

    private func toggleSession() {
        if isSessionActive {
            // Pause
            isSessionActive = false
            timer?.invalidate()
            timer = nil
            if let start = sessionStartDate {
                accumulatedDuration += Date().timeIntervalSince(start)
            }
            sessionStartDate = nil
            breathScale = 1.0
            isBreathing = false
        } else {
            // Start
            isSessionActive = true
            sessionStartDate = Date()
            triggerBreathCycle()

            timer = Timer.scheduledTimer(withTimeInterval: breathDuration, repeats: true) { _ in
                triggerBreathCycle()
            }
        }
    }

    private func triggerBreathCycle() {
        isBreathing.toggle()
        breathScale = isBreathing ? 1.5 : 1.0

        let generator = UIImpactFeedbackGenerator(style: isBreathing ? .soft : .light)
        generator.prepare()
        generator.impactOccurred()
    }

    private func finishSession() {
        if isSessionActive {
            toggleSession() // Pause to update accumulated time
        }

        if accumulatedDuration > 0 {
            let endDate = Date()
            let startDate = endDate.addingTimeInterval(-accumulatedDuration)

            HealthKitManager.shared.saveMindfulSession(startDate: startDate, endDate: endDate) { success, error in
                if !success, let error = error {
                    print("Error saving mindful session: \(error.localizedDescription)")
                }
            }
        }

        presentationMode.wrappedValue.dismiss()
    }

    private func timeString(from timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
