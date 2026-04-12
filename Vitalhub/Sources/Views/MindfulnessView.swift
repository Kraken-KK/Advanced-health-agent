import SwiftUI

struct MindfulnessView: View {
    @Environment(\.presentationMode) var presentationMode
    @ObservedObject var healthKitManager = HealthKitManager.shared

    @State private var isRunning = false
    @State private var timeElapsed: TimeInterval = 0
    @State private var timer: Timer?
    @State private var showCompletionMessage = false
    @State private var isPulsing = false
    @State private var startDate: Date? = nil

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack(spacing: 40) {
                HStack {
                    Spacer()
                    Button(action: {
                        stopTimer()
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.gray)
                    }
                    .padding()
                }

                Text("Mindful Session")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                ZStack {
                    Circle()
                        .fill(Theme.glassGradient)
                        .frame(width: 250, height: 250)
                        .scaleEffect(isPulsing ? 1.1 : 1.0)
                        .animation(isRunning ? Animation.easeInOut(duration: 4.0).repeatForever(autoreverses: true) : .default, value: isPulsing)

                    Circle()
                        .stroke(Color.white.opacity(0.3), lineWidth: 2)
                        .frame(width: 250, height: 250)

                    Text(timeString(time: timeElapsed))
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                }

                if showCompletionMessage {
                    Text("Session saved to HealthKit.")
                        .font(.headline)
                        .foregroundColor(.green)
                        .transition(.opacity)
                }

                Spacer()

                Button(action: {
                    HapticsManager.shared.impact(style: .medium)
                    if isRunning {
                        stopTimer()
                        saveSession()
                    } else {
                        startTimer()
                    }
                }) {
                    Text(isRunning ? "Finish" : "Start")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .frame(width: 200, height: 60)
                        .background(isRunning ? Color.red : Theme.accent)
                        .cornerRadius(30)
                        .shadow(color: (isRunning ? Color.red : Theme.accent).opacity(0.5), radius: 10, x: 0, y: 5)
                }
                .padding(.bottom, 50)
            }
        }
        .onDisappear {
            stopTimer()
        }
    }

    private func startTimer() {
        isRunning = true
        isPulsing = true
        showCompletionMessage = false
        if startDate == nil {
            startDate = Date()
        }
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if let start = startDate {
                timeElapsed = Date().timeIntervalSince(start)
            }
        }
    }

    private func stopTimer() {
        isRunning = false
        isPulsing = false
        timer?.invalidate()
        timer = nil
        startDate = nil
    }

    private func saveSession() {
        if timeElapsed > 60 { // Only save if more than 1 minute
            let minutes = timeElapsed / 60.0
            healthKitManager.saveMindfulSession(minutes: minutes) { success, _ in
                if success {
                    HapticsManager.shared.notification(type: .success)
                    withAnimation {
                        showCompletionMessage = true
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        presentationMode.wrappedValue.dismiss()
                    }
                } else {
                    HapticsManager.shared.notification(type: .error)
                }
            }
        } else {
            // Less than a minute, just dismiss
            presentationMode.wrappedValue.dismiss()
        }
    }

    private func timeString(time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
