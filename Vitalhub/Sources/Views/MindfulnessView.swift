import SwiftUI

struct MindfulnessView: View {
    @State private var timer: Timer? = nil
    @State private var startDate: Date? = nil
    @State private var elapsedTime: TimeInterval = 0
    @State private var isActive: Bool = false

    var isBreathingIn: Bool {
        Int(elapsedTime) % 8 < 4
    }

    var timeString: String {
        let minutes = Int(elapsedTime) / 60
        let seconds = Int(elapsedTime) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack(spacing: 40) {
                Text("Mindfulness")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(Theme.primary)

                ZStack {
                    Circle()
                        .fill(Theme.accent.opacity(0.2))
                        .frame(width: 250, height: 250)
                        .scaleEffect(isActive && isBreathingIn ? 1.2 : 0.8)
                        .animation(.easeInOut(duration: 4.0), value: isBreathingIn)
                        .animation(.easeInOut(duration: 4.0), value: isActive)

                    Circle()
                        .fill(Theme.accent.opacity(0.4))
                        .frame(width: 200, height: 200)
                        .scaleEffect(isActive && isBreathingIn ? 1.3 : 0.9)
                        .animation(.easeInOut(duration: 4.0).delay(0.1), value: isBreathingIn)
                        .animation(.easeInOut(duration: 4.0).delay(0.1), value: isActive)

                    Text(isActive ? (isBreathingIn ? "Breathe In" : "Breathe Out") : "Ready")
                        .font(.title)
                        .fontWeight(.medium)
                        .foregroundColor(Theme.textPrimary)
                }
                .padding(.vertical, 40)

                Text(timeString)
                    .font(.system(size: 60, weight: .light, design: .monospaced))
                    .foregroundColor(Theme.textPrimary)

                HStack(spacing: 30) {
                    Button(action: startTimer) {
                        Image(systemName: "play.fill")
                            .font(.title)
                            .foregroundColor(Theme.textPrimary)
                            .padding()
                            .frame(width: 80, height: 80)
                            .modifier(GlassModifier(cornerRadius: 40, opacity: 0.6))
                    }
                    .disabled(isActive)
                    .opacity(isActive ? 0.5 : 1.0)

                    Button(action: stopTimer) {
                        Image(systemName: "stop.fill")
                            .font(.title)
                            .foregroundColor(Theme.textPrimary)
                            .padding()
                            .frame(width: 80, height: 80)
                            .modifier(GlassModifier(cornerRadius: 40, opacity: 0.6))
                    }
                    .disabled(!isActive)
                    .opacity(!isActive ? 0.5 : 1.0)
                }
            }
        }
        .onDisappear {
            stopTimer()
        }
    }

    private func startTimer() {
        guard !isActive else { return }
        isActive = true
        startDate = Date() - elapsedTime
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            if let start = startDate {
                elapsedTime = Date().timeIntervalSince(start)
            }
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
        isActive = false
        // Keep elapsed time to allow pausing/resuming, or reset it if desired.
        // For mindfulness, pausing makes sense.
    }
}
