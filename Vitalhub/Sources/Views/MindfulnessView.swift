import SwiftUI

struct MindfulnessView: View {
    @State private var isBreathing = false
    @State private var elapsedTime: TimeInterval = 0
    @State private var startDate: Date? = nil
    @State private var timer: Timer? = nil
    @State private var sessionID: UUID? = nil

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack(spacing: 40) {
                Text("Mindfulness")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(Theme.primary)

                Spacer()

                ZStack {
                    Circle()
                        .fill(Theme.accent.opacity(0.2))
                        .frame(width: 250, height: 250)
                        .scaleEffect(isBreathing ? 1.2 : 0.8)
                        .animation(isBreathing ? .easeInOut(duration: 4.0).repeatForever(autoreverses: true) : .easeOut(duration: 1.0), value: isBreathing)

                    Circle()
                        .fill(Theme.accent.opacity(0.4))
                        .frame(width: 200, height: 200)
                        .scaleEffect(isBreathing ? 1.2 : 0.8)
                        .animation(isBreathing ? .easeInOut(duration: 4.0).repeatForever(autoreverses: true).delay(0.2) : .easeOut(duration: 1.0), value: isBreathing)

                    Circle()
                        .fill(Theme.accent)
                        .frame(width: 150, height: 150)
                        .scaleEffect(isBreathing ? 1.2 : 0.8)
                        .animation(isBreathing ? .easeInOut(duration: 4.0).repeatForever(autoreverses: true).delay(0.4) : .easeOut(duration: 1.0), value: isBreathing)

                    Text(instructionText)
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                }
                .frame(width: 300, height: 300)

                Spacer()

                VStack(spacing: 16) {
                    Text(timeString(from: elapsedTime))
                        .font(.system(size: 48, weight: .thin, design: .monospaced))
                        .foregroundColor(Theme.primary)

                    Button(action: toggleSession) {
                        Text(isBreathing ? "Stop" : "Start Breathing")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .modifier(GlassModifier(cornerRadius: Theme.cornerRadius, opacity: 0.8))
                    }
                    .padding(.horizontal, Theme.padding)
                }
                .padding(.bottom, 40)
            }
        }
        .onDisappear {
            stopSession()
        }
    }

    private var instructionText: String {
        if !isBreathing {
            return "Ready"
        }
        let cycleTime = Int(elapsedTime) % 8
        return cycleTime < 4 ? "Breathe In" : "Breathe Out"
    }

    private func toggleSession() {
        if isBreathing {
            stopSession()
        } else {
            startSession()
        }
        HapticsManager.shared.impact(style: .medium)
    }

    private func startSession() {
        isBreathing = true
        startDate = Date()
        let currentSessionID = UUID()
        sessionID = currentSessionID

        var lastHapticCycle = -1
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            guard let start = startDate else { return }
            elapsedTime = Date().timeIntervalSince(start)

            let cycleTime = Int(elapsedTime) % 8

            // Trigger haptic at the transition of inhale/exhale
            if cycleTime == 4 && lastHapticCycle != 4 {
                triggerHaptic(for: currentSessionID)
                lastHapticCycle = 4
            } else if cycleTime == 0 && lastHapticCycle != 0 && elapsedTime > 0.5 {
                triggerHaptic(for: currentSessionID)
                lastHapticCycle = 0
            }
        }
    }

    private func triggerHaptic(for id: UUID) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            if self.sessionID == id {
                HapticsManager.shared.impact(style: .soft)
            }
        }
    }

    private func stopSession() {
        isBreathing = false
        timer?.invalidate()
        timer = nil
        startDate = nil
        elapsedTime = 0
        sessionID = nil
    }

    private func timeString(from timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
