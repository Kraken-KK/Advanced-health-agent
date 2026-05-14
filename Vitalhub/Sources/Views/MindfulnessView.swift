import SwiftUI
import HealthKit

struct MindfulnessView: View {
    @Environment(\.dismiss) var dismiss

    @State private var isActive = false
    @State private var timeRemaining = 60 // 1 minute session default
    @State private var sessionDuration = 60
    @State private var timer: Timer? = nil
    @State private var sessionStartDate: Date? = nil
    @State private var isBreathingIn = true
    @State private var breathScale: CGFloat = 1.0

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            VStack {
                HStack {
                    Button(action: {
                        stopSession()
                        dismiss()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.gray)
                    }
                    Spacer()
                }
                .padding()

                Spacer()

                Text(isActive ? (isBreathingIn ? "Breathe In..." : "Breathe Out...") : "Ready to relax?")
                    .font(.title)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                    .animation(.easeInOut, value: isBreathingIn)

                Spacer()

                // Breathing Animation Circle
                ZStack {
                    Circle()
                        .fill(Color.purple.opacity(0.3))
                        .frame(width: 250, height: 250)
                        .scaleEffect(breathScale)

                    Circle()
                        .fill(Color.purple.opacity(0.5))
                        .frame(width: 200, height: 200)
                        .scaleEffect(breathScale * 0.9)

                    Circle()
                        .fill(Color.purple.opacity(0.8))
                        .frame(width: 150, height: 150)
                        .scaleEffect(breathScale * 0.8)

                    Image(systemName: "wind")
                        .font(.system(size: 50))
                        .foregroundColor(.white)
                }
                .padding(.vertical, 40)

                Spacer()

                Text(timeString(time: timeRemaining))
                    .font(.system(size: 50, weight: .thin, design: .monospaced))
                    .padding(.bottom, 20)

                Button(action: {
                    if isActive {
                        stopSession()
                    } else {
                        startSession()
                    }
                }) {
                    Text(isActive ? "Stop" : "Start")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(width: 200, height: 50)
                        .background(isActive ? Color.red : Color.purple)
                        .cornerRadius(25)
                }
                .padding(.bottom, 40)
            }
        }
        .onDisappear {
            stopSession()
        }
    }

    private func startSession() {
        isActive = true
        sessionStartDate = Date()
        timeRemaining = sessionDuration

        // Start breathing cycle state correctly
        isBreathingIn = true
        withAnimation(.easeInOut(duration: 4.0)) {
            breathScale = 1.5
        }

        // Main timer for tracking total duration
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            guard let startDate = sessionStartDate else { return }
            let elapsed = Int(Date().timeIntervalSince(startDate))
            let remaining = sessionDuration - elapsed

            if remaining <= 0 {
                completeSession()
            } else {
                timeRemaining = remaining

                // 4 seconds in, 4 seconds out
                let cycleElapsed = elapsed % 8
                let targetBreathingIn = cycleElapsed < 4

                if isBreathingIn != targetBreathingIn {
                    triggerBreathingCycle()
                }
            }
        }
    }

    private func triggerBreathingCycle() {
        isBreathingIn.toggle()

        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()

        withAnimation(.easeInOut(duration: 4.0)) {
            breathScale = isBreathingIn ? 1.5 : 1.0
        }
    }

    private func stopSession() {
        isActive = false
        timer?.invalidate()
        timer = nil
        withAnimation(.easeOut(duration: 1.0)) {
            breathScale = 1.0
            isBreathingIn = true // Reset text
        }
    }

    private func completeSession() {
        stopSession()
        timeRemaining = 0

        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)

        if let startDate = sessionStartDate {
            HealthKitManager.shared.saveMindfulSession(startDate: startDate, endDate: Date()) { success, error in
                if success {
                    print("Successfully saved mindful session to HealthKit.")
                } else if let error = error {
                    print("Error saving mindful session: \(error.localizedDescription)")
                }
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            dismiss()
        }
    }

    private func timeString(time: Int) -> String {
        let minutes = time / 60
        let seconds = time % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

struct MindfulnessView_Previews: PreviewProvider {
    static var previews: some View {
        MindfulnessView()
    }
}
