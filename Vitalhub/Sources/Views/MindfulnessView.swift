import SwiftUI
import HealthKit

struct MindfulnessView: View {
    @Environment(\.dismiss) var dismiss

    @State private var isBreathing = false
    @State private var breathScale: CGFloat = 0.5
    @State private var phaseText: String = "Ready"
    @State private var sessionActive = false
    @State private var timeRemaining = 60 // 1 minute default
    @State private var timer: Timer?
    @State private var sessionStartDate: Date?

    var body: some View {
        ZStack {
            Theme.darkGlassGradient
                .ignoresSafeArea()

            VStack {
                HStack {
                    Spacer()
                    Button(action: endSession) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.largeTitle)
                            .foregroundColor(.white.opacity(0.6))
                    }
                }
                .padding()

                Spacer()

                Text(phaseText)
                    .font(.title)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                    .animation(.easeInOut, value: phaseText)
                    .padding(.bottom, 40)

                ZStack {
                    Circle()
                        .fill(Color.blue.opacity(0.3))
                        .frame(width: 300, height: 300)
                        .scaleEffect(breathScale)

                    Circle()
                        .fill(Theme.glassGradient)
                        .frame(width: 150, height: 150)
                        .glassEffect(cornerRadius: 75, opacity: 0.8)

                    if sessionActive {
                        Text("\(timeRemaining)s")
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    } else {
                        Image(systemName: "wind")
                            .font(.system(size: 50))
                            .foregroundColor(.white)
                    }
                }
                .padding(.bottom, 60)

                Spacer()

                Button(action: toggleSession) {
                    Text(sessionActive ? "End Session" : "Start Breathing")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(sessionActive ? Color.red.opacity(0.8) : Color.blue.opacity(0.8))
                        .cornerRadius(15)
                        .padding(.horizontal, 40)
                        .padding(.bottom, 40)
                }
            }
        }
        .onDisappear {
            timer?.invalidate()
        }
    }

    private func toggleSession() {
        if sessionActive {
            endSession()
        } else {
            startSession()
        }
    }

    private func startSession() {
        sessionActive = true
        sessionStartDate = Date()
        timeRemaining = 60
        startBreathingCycle()

        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if timeRemaining > 0 {
                timeRemaining -= 1
            } else {
                endSession()
            }
        }
    }

    private func endSession() {
        sessionActive = false
        timer?.invalidate()
        timer = nil

        withAnimation(.easeInOut(duration: 1.0)) {
            breathScale = 0.5
            phaseText = "Session Complete"
        }

        if let start = sessionStartDate {
            let duration = Date().timeIntervalSince(start)
            if duration > 10 { // Only save if longer than 10 seconds
                HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: Date()) { success, error in
                    if success {
                        print("Mindful session saved successfully")
                    } else if let error = error {
                        print("Failed to save mindful session: \(error.localizedDescription)")
                    }
                }
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            dismiss()
        }
    }

    private func startBreathingCycle() {
        guard sessionActive else { return }

        // Inhale (4 seconds)
        withAnimation(.easeInOut(duration: 4.0)) {
            breathScale = 1.0
            phaseText = "Inhale..."
        }

        // Hold (7 seconds)
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
            guard self.sessionActive else { return }
            self.phaseText = "Hold..."

            // Exhale (8 seconds)
            DispatchQueue.main.asyncAfter(deadline: .now() + 7.0) {
                guard self.sessionActive else { return }
                withAnimation(.easeInOut(duration: 8.0)) {
                    self.breathScale = 0.5
                    self.phaseText = "Exhale..."
                }

                // Repeat
                DispatchQueue.main.asyncAfter(deadline: .now() + 8.0) {
                    if self.sessionActive {
                        self.startBreathingCycle()
                    }
                }
            }
        }
    }
}
