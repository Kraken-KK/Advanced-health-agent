import SwiftUI

struct MindfulnessView: View {
    @State private var isSessionActive = false
    @State private var startDate: Date? = nil
    @State private var accumulatedTime: TimeInterval = 0
    @State private var breathScale: CGFloat = 1.0
    @State private var displayDuration: TimeInterval = 0
    @State private var timer: Timer? = nil

    @Environment(\.presentationMode) var presentationMode

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            VStack(spacing: 40) {
                HStack {
                    Spacer()
                    Button(action: {
                        endSession(save: false)
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.gray)
                    }
                    .padding()
                }

                Text("Mindfulness")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text(timeString(time: displayDuration))
                    .font(.system(size: 48, weight: .thin, design: .monospaced))
                    .padding()

                Spacer()

                ZStack {
                    Circle()
                        .fill(Theme.accent.opacity(0.3))
                        .frame(width: 200, height: 200)
                        .scaleEffect(breathScale)

                    Circle()
                        .fill(Theme.accent.opacity(0.6))
                        .frame(width: 150, height: 150)
                        .scaleEffect(breathScale * 0.8)

                    Image(systemName: "wind")
                        .font(.system(size: 50))
                        .foregroundColor(.white)
                }
                .padding()

                Spacer()

                HStack(spacing: 30) {
                    Button(action: toggleSession) {
                        Image(systemName: isSessionActive ? "pause.circle.fill" : "play.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(Theme.accent)
                    }

                    if accumulatedTime > 0 || isSessionActive {
                        Button(action: {
                            endSession(save: true)
                        }) {
                            Image(systemName: "stop.circle.fill")
                                .font(.system(size: 60))
                                .foregroundColor(.red)
                        }
                    }
                }
                .padding(.bottom, 50)
            }
        }
        .onDisappear {
            endSession(save: false)
        }
    }

    private func toggleSession() {
        if isSessionActive {
            // Pause
            isSessionActive = false
            timer?.invalidate()
            timer = nil
            if let start = startDate {
                accumulatedTime += Date().timeIntervalSince(start)
            }
            startDate = nil
            withAnimation(.easeInOut(duration: 1.0)) {
                breathScale = 1.0
            }
        } else {
            // Resume/Start
            isSessionActive = true
            startDate = Date()

            // UI Update Timer
            timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
                if let start = startDate {
                    displayDuration = accumulatedTime + Date().timeIntervalSince(start)
                }
            }

            startBreathingAnimation()
        }
    }

    private func startBreathingAnimation() {
        guard isSessionActive else { return }
        withAnimation(.easeInOut(duration: 4.0).repeatForever(autoreverses: true)) {
            breathScale = 1.5
        }
    }

    private func endSession(save: Bool) {
        timer?.invalidate()
        timer = nil

        var totalTime = accumulatedTime
        if let start = startDate {
            totalTime += Date().timeIntervalSince(start)
        }

        if save && totalTime > 0 {
            let endDate = Date()
            let sessionStartDate = endDate.addingTimeInterval(-totalTime)
            HealthKitManager.shared.saveMindfulSession(startDate: sessionStartDate, endDate: endDate) { success, _ in
                if success {
                    HapticsManager.shared.notification(type: .success)
                }
            }
        }

        isSessionActive = false
        startDate = nil
        accumulatedTime = 0
        displayDuration = 0
        withAnimation(.easeInOut(duration: 1.0)) {
            breathScale = 1.0
        }

        if save {
             presentationMode.wrappedValue.dismiss()
        }
    }

    private func timeString(time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
