import SwiftUI
import HealthKit

struct MindfulnessView: View {
    @Environment(\.presentationMode) var presentationMode

    @State private var isActive: Bool = false
    @State private var sessionStarted: Bool = false
    @State private var timeRemaining: Int = 300 // 5 minutes default
    @State private var totalDuration: Int = 300 // default 5 minutes

    // Animation states
    @State private var breathScale: CGFloat = 1.0
    @State private var isBreathingIn: Bool = true
    @State private var breathingTimer: Timer?

    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    // For smooth breathing animation
    let breathDuration: Double = 4.0 // 4 seconds in, 4 seconds out

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            VStack(spacing: 40) {
                // Header
                HStack {
                    Button(action: {
                        endSessionPrematurely()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.gray)
                    }
                    Spacer()
                    Text("Mindfulness")
                        .font(.title2)
                        .fontWeight(.bold)
                    Spacer()
                    // Hidden view to keep title centered
                    Image(systemName: "xmark.circle.fill")
                        .font(.title)
                        .foregroundColor(.clear)
                }
                .padding()

                Spacer()

                // Breathing Animation
                ZStack {
                    // Outer glow rings
                    Circle()
                        .fill(Color.purple.opacity(0.1))
                        .frame(width: 250, height: 250)
                        .scaleEffect(isActive ? 1.2 : 1.0)

                    Circle()
                        .fill(Color.purple.opacity(0.2))
                        .frame(width: 200, height: 200)
                        .scaleEffect(isActive ? 1.4 : 1.0)

                    // Main breathing circle
                    Circle()
                        .fill(
                            LinearGradient(gradient: Gradient(colors: [.purple, .blue]), startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .frame(width: 150, height: 150)
                        .scaleEffect(breathScale)
                        .shadow(color: .purple.opacity(0.5), radius: 20, x: 0, y: 10)

                    // Instructions
                    Text(isActive ? (isBreathingIn ? "Breathe In" : "Breathe Out") : "Ready")
                        .font(.headline)
                        .foregroundColor(.white)
                }
                .animation(isActive ? .easeInOut(duration: breathDuration).repeatForever(autoreverses: true) : .easeOut(duration: 1.0), value: isActive)

                Spacer()

                // Timer
                if sessionStarted {
                    Text(timeString(from: timeRemaining))
                        .font(.system(size: 48, weight: .thin, design: .monospaced))
                        .foregroundColor(.primary)
                } else {
                    Text("5:00")
                        .font(.system(size: 48, weight: .thin, design: .monospaced))
                        .foregroundColor(.primary)
                }

                // Controls
                Button(action: {
                    toggleSession()
                }) {
                    Text(sessionStarted ? (isActive ? "Pause" : "Resume") : "Start Session")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(gradient: Gradient(colors: [Color.purple, Color.blue]), startPoint: .leading, endPoint: .trailing)
                        )
                        .cornerRadius(15)
                        .shadow(color: Color.purple.opacity(0.3), radius: 10, x: 0, y: 5)
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 40)
            }
        }
        .onReceive(timer) { _ in
            guard isActive else { return }

            if timeRemaining > 0 {
                timeRemaining -= 1
            } else {
                finishSession()
            }
        }
        .onDisappear {
            // Cancel timer when view disappears
            isActive = false
            breathingTimer?.invalidate()
            breathingTimer = nil
        }
    }

    // MARK: - Actions

    private func toggleSession() {
        if !sessionStarted {
            // First start
            sessionStarted = true
        }

        isActive.toggle()

        if isActive {
            // Start/resume animation cycle
            startBreathingCycle()

            // Trigger haptic for start/resume
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.prepare()
            generator.impactOccurred()
        } else {
            breathingTimer?.invalidate()
            breathingTimer = nil
            // Reset breathScale so animation delta can trigger upon resume
            breathScale = 1.0
        }
    }

    private func startBreathingCycle() {
        // Initial state set for the animation to transition towards
        breathScale = 1.5
        isBreathingIn = true

        // Invalidate any existing timer to prevent leaks
        breathingTimer?.invalidate()

        breathingTimer = Timer.scheduledTimer(withTimeInterval: breathDuration, repeats: true) { _ in
            guard self.isActive else { return }

            DispatchQueue.main.async {
                self.isBreathingIn.toggle()

                // Haptic feedback for each breath phase change
                let generator = UIImpactFeedbackGenerator(style: .light)
                generator.impactOccurred()
            }
        }
    }

    private func finishSession() {
        isActive = false
        breathingTimer?.invalidate()
        breathingTimer = nil
        breathScale = 1.0

        // Haptic for completion
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)

        // Calculate the actual duration spent meditating
        let elapsed = totalDuration - timeRemaining

        if elapsed > 0 {
            let end = Date()
            let start = end.addingTimeInterval(-Double(elapsed))

            HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: end) { success, error in
                if success {
                    print("Mindful session saved successfully")
                } else if let error = error {
                    print("Failed to save mindful session: \(error.localizedDescription)")
                }
            }
        }

        // Dismiss after short delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            presentationMode.wrappedValue.dismiss()
        }
    }

    private func endSessionPrematurely() {
        isActive = false
        breathingTimer?.invalidate()
        breathingTimer = nil
        breathScale = 1.0

        // If they did at least 1 minute, save it
        let elapsed = totalDuration - timeRemaining
        if sessionStarted && elapsed >= 60 { // At least 1 minute
            let end = Date()
            let start = end.addingTimeInterval(-Double(elapsed))
            HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: end) { _, _ in }
        }

        presentationMode.wrappedValue.dismiss()
    }

    // MARK: - Helpers

    private func timeString(from totalSeconds: Int) -> String {
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}
