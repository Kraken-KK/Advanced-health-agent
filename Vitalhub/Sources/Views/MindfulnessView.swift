import SwiftUI

struct MindfulnessView: View {
    @Environment(\.dismiss) var dismiss
    @State private var isBreathingIn = false
    @State private var timeRemaining = 300 // 5 minutes default
    @State private var timer: Timer?
    @State private var sessionStartDate: Date?
    @State private var showCompletion = false

    // Total cycle duration (4s inhale + 4s exhale = 8s)
    let cycleDuration: TimeInterval = 8.0

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack(spacing: 40) {
                // Header
                HStack {
                    Button(action: {
                        endSession(early: true)
                    }) {
                        Image(systemName: "xmark")
                            .font(.title2)
                            .foregroundColor(.primary)
                            .padding()
                            .background(Theme.glassGradient)
                            .clipShape(Circle())
                    }
                    Spacer()
                    Text("Mindfulness")
                        .font(.title2)
                        .fontWeight(.bold)
                    Spacer()
                    // Hidden view for balance
                    Image(systemName: "xmark")
                        .font(.title2)
                        .opacity(0)
                        .padding()
                }
                .padding(.horizontal)

                Spacer()

                // Breathing Animation
                ZStack {
                    // Outer glow
                    Circle()
                        .fill(Color.purple.opacity(0.3))
                        .frame(width: 250, height: 250)
                        .scaleEffect(isBreathingIn ? 1.2 : 0.8)
                        .blur(radius: 20)

                    // Inner solid
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [.purple, .blue]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 200, height: 200)
                        .scaleEffect(isBreathingIn ? 1.2 : 0.8)
                        .shadow(color: .purple.opacity(0.5), radius: 10, x: 0, y: 5)

                    // Text indicator
                    Text(isBreathingIn ? "Breathe In" : "Breathe Out")
                        .font(.title)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                        .animation(nil, value: isBreathingIn) // Prevent text crossfade
                }
                .animation(.easeInOut(duration: cycleDuration / 2), value: isBreathingIn)

                Spacer()

                // Timer
                Text(timeString(from: timeRemaining))
                    .font(.system(size: 40, weight: .thin, design: .monospaced))
                    .foregroundColor(.primary)

                // Start/Stop Button
                Button(action: {
                    if timer == nil {
                        startSession()
                    } else {
                        endSession(early: false)
                    }
                }) {
                    Text(timer == nil ? "Start" : "End Session")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(timer == nil ? Color.green : Color.red)
                        .cornerRadius(15)
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 30)
            }
        }
        .onDisappear {
            timer?.invalidate()
        }
        .alert("Session Complete", isPresented: $showCompletion) {
            Button("Done") {
                dismiss()
            }
        } message: {
            Text("Your mindful minutes have been saved to Apple Health.")
        }
    }

    private func startSession() {
        sessionStartDate = Date()

        // Initial state for animation
        isBreathingIn = true

        // Initial haptic
        triggerHaptic()

        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            guard let startDate = sessionStartDate else { return }
            let elapsedTime = Date().timeIntervalSince(startDate)
            let remaining = max(0, 300 - Int(elapsedTime))

            DispatchQueue.main.async {
                timeRemaining = remaining

                // Check if we need to switch breathing phases (every 4 seconds)
                // Use the elapsed time to accurately determine the phase
                let currentPhase = Int(elapsedTime) % Int(cycleDuration)
                let shouldBeBreathingIn = currentPhase < Int(cycleDuration / 2)

                if shouldBeBreathingIn != isBreathingIn {
                    isBreathingIn = shouldBeBreathingIn
                    triggerHaptic()
                }

                if remaining == 0 {
                    endSession(early: false)
                }
            }
        }
    }

    private func endSession(early: Bool) {
        timer?.invalidate()
        timer = nil

        // Reset animation state cleanly
        isBreathingIn = false

        guard let start = sessionStartDate else {
            dismiss()
            return
        }

        let end = Date()
        let duration = end.timeIntervalSince(start)

        // Only save if session was longer than 10 seconds
        if duration > 10 {
            HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: end) { success, _ in
                if success && !early {
                    DispatchQueue.main.async {
                        showCompletion = true
                    }
                } else {
                    DispatchQueue.main.async {
                        dismiss()
                    }
                }
            }
        } else {
            dismiss()
        }
    }

    private func triggerHaptic() {
        let generator = UIImpactFeedbackGenerator(style: .soft)
        generator.prepare()
        generator.impactOccurred()
    }

    private func timeString(from seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%02d:%02d", m, s)
    }
}
