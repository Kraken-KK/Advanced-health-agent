import SwiftUI
import HealthKit

struct MindfulnessView: View {
    @Environment(\.presentationMode) var presentationMode

    @State private var isActive = false
    @State private var breathScale: CGFloat = 1.0
    @State private var sessionStartDate: Date?
    @State private var accumulatedTime: TimeInterval = 0
    @State private var lastHapticCycle: Int = 0
    @State private var isBreathingIn = false
    @State private var displayTime: TimeInterval = 0

    let duration: TimeInterval = 4.0 // 4 seconds in, 4 seconds out
    let timer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            VStack {
                HStack {
                    Spacer()
                    Button(action: {
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.gray)
                    }
                    .padding()
                }
                Spacer()
            }

            VStack(spacing: 50) {
                Text(isBreathingIn ? "Breathe in..." : "Breathe out...")
                    .font(.title)
                    .fontWeight(.medium)
                    .foregroundColor(Theme.primary)
                    .opacity(isActive ? 1.0 : 0.7)
                    .animation(.easeInOut(duration: 0.5), value: isBreathingIn)

                ZStack {
                    Circle()
                        .fill(Theme.accent.opacity(0.3))
                        .frame(width: 250, height: 250)
                        .scaleEffect(breathScale)

                    Circle()
                        .fill(Theme.accent.opacity(0.5))
                        .frame(width: 180, height: 180)
                        .scaleEffect(breathScale)

                    Circle()
                        .fill(Theme.accent)
                        .frame(width: 100, height: 100)
                }
                .animation(isActive ? .easeInOut(duration: duration).repeatForever(autoreverses: true) : .easeInOut(duration: 1.0), value: isActive)

                Text(timeString(from: displayTime))
                    .font(.system(size: 40, weight: .light, design: .monospaced))
                    .foregroundColor(Theme.primary)

                HStack(spacing: 40) {
                    Button(action: toggleSession) {
                        Image(systemName: isActive ? "pause.circle.fill" : "play.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(Theme.accent)
                    }

                    Button(action: finishSession) {
                        Image(systemName: "stop.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.red)
                    }
                    .disabled(currentSessionTime == 0)
                    .opacity(currentSessionTime == 0 ? 0.5 : 1.0)
                }
            }
        }
        .onReceive(timer) { _ in
            guard isActive else { return }

            let elapsed = currentSessionTime
            displayTime = elapsed

            let cycle = Int(elapsed / duration)
            if cycle > lastHapticCycle {
                lastHapticCycle = cycle
                let generator = UIImpactFeedbackGenerator(style: .medium)
                generator.impactOccurred()

                // Toggle text state based on cycle count. 0 = in, 1 = out, 2 = in...
                isBreathingIn = (cycle % 2 == 0)
            }
        }
    }

    private var currentSessionTime: TimeInterval {
        if let start = sessionStartDate {
            return accumulatedTime + Date().timeIntervalSince(start)
        }
        return accumulatedTime
    }

    private func toggleSession() {
        if isActive {
            // Pause
            if let start = sessionStartDate {
                accumulatedTime += Date().timeIntervalSince(start)
            }
            sessionStartDate = nil
            isActive = false
            breathScale = 1.0 // Reset baseline
        } else {
            // Start or Resume
            sessionStartDate = Date()
            isActive = true
            breathScale = 1.5 // Target scale

            lastHapticCycle = Int(currentSessionTime / duration)
            isBreathingIn = (lastHapticCycle % 2 == 0)

            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.prepare()
            generator.impactOccurred()
        }
    }

    private func finishSession() {
        if isActive {
            toggleSession() // Pause to update accumulatedTime
        }

        let totalTime = accumulatedTime
        if totalTime > 0 {
            let endDate = Date()
            let startDate = endDate.addingTimeInterval(-totalTime)

            HealthKitManager.shared.saveMindfulSession(startDate: startDate, endDate: endDate) { success, error in
                if success {
                    print("Mindful session saved successfully.")
                } else if let error = error {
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
