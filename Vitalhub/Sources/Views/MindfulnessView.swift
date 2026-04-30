import SwiftUI
import HealthKit

struct MindfulnessView: View {
    @State private var isBreathing = false
    @State private var sessionTime: TimeInterval = 0
    @State private var timer: Timer? = nil
    @State private var startDate: Date? = nil
    @State private var showCompletion = false

    // Inhaling vs Exhaling text phase
    @State private var phaseText = "Breathe In"

    let targetDuration: TimeInterval = 60 // 1 minute session for demo

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack(spacing: 40) {
                // Header
                Text("Mindfulness")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)

                Spacer()

                // Breathing Animation
                ZStack {
                    // Outer glow rings
                    Circle()
                        .fill(Theme.accent.opacity(0.1))
                        .frame(width: 300, height: 300)
                        .scaleEffect(isBreathing ? 1.2 : 0.8)
                        .animation(Animation.easeInOut(duration: 4.0).repeatForever(autoreverses: true), value: isBreathing)

                    Circle()
                        .fill(Theme.accent.opacity(0.2))
                        .frame(width: 250, height: 250)
                        .scaleEffect(isBreathing ? 1.1 : 0.9)
                        .animation(Animation.easeInOut(duration: 4.0).repeatForever(autoreverses: true), value: isBreathing)

                    // Main orb
                    Circle()
                        .fill(LinearGradient(gradient: Gradient(colors: [Theme.accent, Theme.accent.opacity(0.6)]), startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 200, height: 200)
                        .scaleEffect(isBreathing ? 1.05 : 0.95)
                        .animation(Animation.easeInOut(duration: 4.0).repeatForever(autoreverses: true), value: isBreathing)
                        .shadow(color: Theme.accent.opacity(0.5), radius: 20, x: 0, y: 10)

                    Text(phaseText)
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .animation(.easeInOut(duration: 1.0), value: phaseText)
                }
                .modifier(GlassModifier(cornerRadius: 150, opacity: 0.2)) // Making it rounded

                Spacer()

                // Progress
                VStack(spacing: 15) {
                    Text(timeString(time: sessionTime))
                        .font(.system(size: 40, weight: .thin, design: .monospaced))

                    ProgressView(value: min(sessionTime / targetDuration, 1.0))
                        .progressViewStyle(LinearProgressViewStyle(tint: Theme.accent))
                        .padding(.horizontal, 40)
                }

                // Controls
                Button(action: toggleSession) {
                    Text(isBreathing ? "Stop Session" : "Start Session")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(width: 200, height: 50)
                        .background(isBreathing ? Color.red.opacity(0.8) : Theme.accent)
                        .cornerRadius(25)
                        .shadow(radius: 5)
                }
                .padding(.bottom, 50)
            }
        }
        .alert("Session Complete", isPresented: $showCompletion) {
            Button("OK", role: .cancel) {
                resetSession()
            }
        } message: {
            Text("Great job! Your mindful session has been saved to HealthKit.")
        }
        .onDisappear {
            stopSession()
        }
    }

    private func toggleSession() {
        if isBreathing {
            stopSession()
        } else {
            startSession()
        }
    }

    private func startSession() {
        isBreathing = true
        let now = Date()
        startDate = now
        sessionTime = 0
        HapticsManager.shared.impact(style: .medium)

        // Timer for duration tracking
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            guard let start = startDate else { return }
            sessionTime = Date().timeIntervalSince(start)

            // Text logic based on elapsed time (simplified: 4s in, 4s out)
            let phase = Int(sessionTime) % 8
            phaseText = phase < 4 ? "Breathe In" : "Breathe Out"

            if sessionTime >= targetDuration {
                completeSession()
            }
        }
    }

    private func stopSession() {
        isBreathing = false
        timer?.invalidate()
        timer = nil
        phaseText = "Ready"
        HapticsManager.shared.impact(style: .light)
    }

    private func completeSession() {
        stopSession()
        showCompletion = true
        HapticsManager.shared.notification(type: .success)

        if let start = startDate {
            let end = Date()
            HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: end) { success, error in
                if !success {
                    print("Failed to save mindful session: \(error?.localizedDescription ?? "Unknown error")")
                }
            }
        }
    }

    private func resetSession() {
        sessionTime = 0
        startDate = nil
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
