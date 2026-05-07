import SwiftUI

struct MindfulnessView: View {
    @State private var isBreathing = false
    @State private var phase = "Ready"
    @State private var timeRemaining = 60
    @State private var timer: Timer? = nil
    @State private var scale: CGFloat = 1.0
    @State private var sessionStartDate: Date? = nil

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack(spacing: 40) {
                Text("Mindful Breathing")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                ZStack {
                    Circle()
                        .fill(Theme.glassGradient)
                        .frame(width: 250, height: 250)
                        .scaleEffect(scale)
                        .animation(isBreathing ? .easeInOut(duration: 4) : .default, value: scale)

                    Text(phase)
                        .font(.title)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                }
                .modifier(GlassModifier())

                Text("\(timeRemaining)s remaining")
                    .font(.headline)
                    .foregroundColor(.white.opacity(0.8))

                Button(action: toggleBreathing) {
                    Text(isBreathing ? "Stop" : "Start")
                        .font(.headline)
                        .frame(width: 150, height: 50)
                        .background(isBreathing ? Color.red : Theme.accent)
                        .foregroundColor(.white)
                        .cornerRadius(Theme.cornerRadius)
                }
                .modifier(GlassModifier())
            }
        }
        .onDisappear {
            stopSession()
        }
    }

    private func toggleBreathing() {
        if isBreathing {
            stopSession()
        } else {
            startSession()
        }
    }

    private func startSession() {
        isBreathing = true
        phase = "Inhale"
        scale = 1.5
        timeRemaining = 60
        sessionStartDate = Date()

        HapticsManager.shared.impact(style: .medium)

        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            timeRemaining -= 1

            if timeRemaining <= 0 {
                stopSession()
                return
            }

            let cycleTime = 60 - timeRemaining
            let modulo = cycleTime % 8

            if modulo == 0 {
                phase = "Inhale"
                scale = 1.5
                HapticsManager.shared.impact(style: .light)
            } else if modulo == 4 {
                phase = "Exhale"
                scale = 1.0
                HapticsManager.shared.impact(style: .light)
            }
        }
    }

    private func stopSession() {
        isBreathing = false
        phase = "Ready"
        scale = 1.0
        timer?.invalidate()
        timer = nil

        if let start = sessionStartDate {
            let end = Date()
            if end.timeIntervalSince(start) >= 60 { // only log full sessions
                 HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: end)
            }
            sessionStartDate = nil
        }

        HapticsManager.shared.impact(style: .medium)
    }
}

struct MindfulnessView_Previews: PreviewProvider {
    static var previews: some View {
        MindfulnessView()
    }
}
