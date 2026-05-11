import SwiftUI
import HealthKit

struct MindfulnessView: View {
    @Environment(\.dismiss) var dismiss

    @State private var isAnimating = false
    @State private var elapsedTime: TimeInterval = 0
    @State private var timer: Timer?
    @State private var startDate: Date?
    @State private var phase: MindfulnessPhase = .inhale
    @State private var lastHapticCycle: Int = 0

    // Config
    let duration: TimeInterval = 60 // 1 minute session default
    let cycleDuration: TimeInterval = 8 // 4s inhale, 4s exhale

    enum MindfulnessPhase: String {
        case inhale = "Breathe In"
        case exhale = "Breathe Out"
        case completed = "Session Complete"
    }

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack(spacing: 40) {
                // Header
                HStack {
                    Button(action: { endSession(save: false) }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Text("Mindfulness")
                        .font(.headline)
                    Spacer()
                    // Placeholder for balance
                    Image(systemName: "circle")
                        .font(.title)
                        .foregroundColor(.clear)
                }
                .padding(.horizontal)

                Spacer()

                // Animation Circle
                ZStack {
                    Circle()
                        .fill(Theme.accent.opacity(0.2))
                        .frame(width: 300, height: 300)
                        .scaleEffect(isAnimating ? 1.2 : 0.8)
                        .animation(.easeInOut(duration: cycleDuration / 2), value: isAnimating)

                    Circle()
                        .fill(Theme.accent.opacity(0.4))
                        .frame(width: 200, height: 200)
                        .scaleEffect(isAnimating ? 1.1 : 0.9)
                        .animation(.easeInOut(duration: cycleDuration / 2), value: isAnimating)

                    Circle()
                        .fill(Theme.accent)
                        .frame(width: 100, height: 100)

                    Text(phase.rawValue)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }

                Spacer()

                // Progress
                VStack(spacing: 10) {
                    Text(timeString(from: duration - elapsedTime))
                        .font(.system(size: 48, weight: .light, design: .monospaced))

                    ProgressView(value: min(elapsedTime / duration, 1.0))
                        .progressViewStyle(LinearProgressViewStyle(tint: Theme.accent))
                        .padding(.horizontal, 40)
                }

                // Action Buttons
                if phase == .completed {
                    Button(action: { endSession(save: true) }) {
                        Text("Finish & Save")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Theme.accent)
                            .cornerRadius(Theme.cornerRadius)
                    }
                    .padding(.horizontal, 40)
                } else {
                    Button(action: {
                        if timer == nil {
                            startSession()
                        } else {
                            endSession(save: elapsedTime > 10)
                        }
                    }) {
                        Text(timer == nil ? "Start" : "Stop")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(timer == nil ? Theme.accent : Color.red)
                            .cornerRadius(Theme.cornerRadius)
                    }
                    .padding(.horizontal, 40)
                }

                Spacer()
            }
            .padding(.top)
        }
        .onDisappear {
            stopTimer()
        }
    }

    private func startSession() {
        startDate = Date()
        elapsedTime = 0
        lastHapticCycle = 0

        // Initial state
        isAnimating = true
        phase = .inhale
        HapticsManager.shared.impact(style: .medium)

        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            guard let start = startDate else { return }
            elapsedTime = Date().timeIntervalSince(start)

            if elapsedTime >= duration {
                completeSession()
                return
            }

            // Sync animation and text based on cycle
            let currentCycle = Int(elapsedTime / (cycleDuration / 2))
            let isEvenCycle = currentCycle % 2 == 0

            if isEvenCycle && phase != .inhale {
                phase = .inhale
                isAnimating = true
                HapticsManager.shared.impact(style: .light)
            } else if !isEvenCycle && phase != .exhale {
                phase = .exhale
                isAnimating = false
                HapticsManager.shared.impact(style: .light)
            }
        }
    }

    private func completeSession() {
        stopTimer()
        phase = .completed
        isAnimating = false
        HapticsManager.shared.notification(type: .success)
    }

    private func endSession(save: Bool) {
        stopTimer()

        if save && elapsedTime > 0 {
            let start = startDate ?? Date().addingTimeInterval(-elapsedTime)
            let end = start.addingTimeInterval(elapsedTime)
            HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: end) { success, _ in
                DispatchQueue.main.async {
                    dismiss()
                }
            }
        } else {
            dismiss()
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func timeString(from timeInterval: TimeInterval) -> String {
        let time = Int(max(timeInterval, 0))
        let minutes = (time % 3600) / 60
        let seconds = (time % 3600) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
