import SwiftUI

struct MindfulnessView: View {
    @Environment(\.dismiss) var dismiss

    @State private var isActive = false
    @State private var elapsedTime: TimeInterval = 0
    @State private var startDate: Date?
    @State private var breathingText = "Tap to Start"
    @State private var circleScale: CGFloat = 1.0

    // Timer to drive updates
    let timer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()

    // We'll use this to only trigger haptic once per phase change
    @State private var lastPhase = -1

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            VStack(spacing: 40) {
                // Header
                HStack {
                    Button(action: {
                        stopSession()
                        dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .font(.title2)
                            .foregroundColor(.gray)
                    }
                    Spacer()
                    Text("Mindfulness")
                        .font(.headline)
                    Spacer()
                    Image(systemName: "brain.head.profile")
                        .font(.title2)
                        .foregroundColor(.clear) // spacer balance
                }
                .padding()

                Spacer()

                // Breathing Animation Circle
                ZStack {
                    Circle()
                        .fill(LinearGradient(
                            gradient: Gradient(colors: [Color.purple.opacity(0.6), Color.purple.opacity(0.2)]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                        .frame(width: 250, height: 250)
                        .scaleEffect(circleScale)
                        // Smooth animation that doesn't conflict with our explicit state updates
                        .animation(.easeInOut(duration: 4.0), value: circleScale)

                    Text(breathingText)
                        .font(.title)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                }
                .onTapGesture {
                    if !isActive {
                        startSession()
                    }
                }

                Spacer()

                // Stats / Status
                if isActive {
                    Text("Duration: \(formatTime(elapsedTime))")
                        .font(.headline)
                        .foregroundColor(.secondary)
                        .padding(.bottom, 40)

                    Button(action: {
                        stopSession()
                    }) {
                        Text("End Session")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.red)
                            .cornerRadius(Theme.cornerRadius)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                } else if elapsedTime > 0 {
                    Text("Completed: \(formatTime(elapsedTime))")
                        .font(.headline)
                        .foregroundColor(.secondary)
                        .padding(.bottom, 60)
                }
            }
        }
        .onReceive(timer) { _ in
            timerTicked()
        }
        .onDisappear {
            if isActive {
                stopSession()
            }
        }
    }

    private func startSession() {
        isActive = true
        startDate = Date()
        elapsedTime = 0
        lastPhase = -1

        // Initial state
        breathingText = "Breathe In"
        circleScale = 1.5

        HapticsManager.shared.impact(style: .light)
    }

    private func stopSession() {
        guard isActive, let start = startDate else { return }

        isActive = false
        circleScale = 1.0
        breathingText = "Session Ended"

        // Final haptic
        HapticsManager.shared.impact(style: .rigid)

        // Save to HealthKit
        let end = Date()
        HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: end) { success, error in
            if let error = error {
                print("Failed to save mindful session: \(error.localizedDescription)")
            } else {
                print("Mindful session saved successfully.")
            }
        }
    }

    private func timerTicked() {
        guard isActive, let start = startDate else { return }

        elapsedTime = Date().timeIntervalSince(start)

        // Breathing cycle logic: 4s inhale, 4s hold, 4s exhale, 4s hold
        // Total cycle: 16 seconds
        let cycleDuration = 16.0
        let currentCycleTime = elapsedTime.truncatingRemainder(dividingBy: cycleDuration)

        let phase = Int(currentCycleTime / 4.0)

        if phase != lastPhase {
            lastPhase = phase

            // Phase changed, update UI and trigger haptic
            HapticsManager.shared.impact(style: .soft)

            switch phase {
            case 0:
                breathingText = "Breathe In"
                circleScale = 1.5
            case 1:
                breathingText = "Hold"
                // keep current scale
            case 2:
                breathingText = "Breathe Out"
                circleScale = 1.0
            case 3:
                breathingText = "Hold"
                // keep current scale
            default:
                break
            }
        }
    }

    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

#Preview {
    MindfulnessView()
}
