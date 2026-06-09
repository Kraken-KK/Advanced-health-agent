import SwiftUI

struct MindfulnessView: View {
    @Environment(\.dismiss) var dismiss

    @State private var isActive = false
    @State private var isBreathing = false
    @State private var breathScale: CGFloat = 1.0

    @State private var accumulatedTime: TimeInterval = 0
    @State private var sessionStartDate: Date?
    @State private var currentSessionDuration: TimeInterval = 0

    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack(spacing: 40) {
                HStack {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .font(.title2)
                            .foregroundColor(.primary)
                            .padding()
                            .background(Color.white.opacity(0.1))
                            .clipShape(Circle())
                    }
                    Spacer()
                    Text("Mindfulness")
                        .font(.headline)
                    Spacer()
                    // Invisible button for symmetry
                    Image(systemName: "xmark")
                        .font(.title2)
                        .padding()
                        .opacity(0)
                }
                .padding(.horizontal)

                Spacer()

                ZStack {
                    Circle()
                        .fill(Theme.accent.opacity(0.2))
                        .frame(width: 250, height: 250)
                        .scaleEffect(breathScale)

                    Circle()
                        .fill(Theme.accent.opacity(0.4))
                        .frame(width: 150, height: 150)
                        .scaleEffect(breathScale)

                    Text(isBreathing ? "Breathe Out" : "Breathe In")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                }
                .animation(isActive ? .easeInOut(duration: 4.0) : .easeOut(duration: 1.0), value: breathScale)

                Spacer()

                Text(timeString(time: accumulatedTime + currentSessionDuration))
                    .font(.system(size: 48, weight: .thin, design: .monospaced))

                HStack(spacing: 20) {
                    Button(action: toggleSession) {
                        Image(systemName: isActive ? "pause.fill" : "play.fill")
                            .font(.title)
                            .foregroundColor(.white)
                            .frame(width: 80, height: 80)
                            .background(isActive ? Color.orange : Theme.primary)
                            .clipShape(Circle())
                            .shadow(color: (isActive ? Color.orange : Theme.primary).opacity(0.3), radius: 10, x: 0, y: 5)
                    }

                    if accumulatedTime > 0 || isActive {
                        Button(action: endSession) {
                            Image(systemName: "stop.fill")
                                .font(.title)
                                .foregroundColor(.white)
                                .frame(width: 80, height: 80)
                                .background(Color.red)
                                .clipShape(Circle())
                                .shadow(color: Color.red.opacity(0.3), radius: 10, x: 0, y: 5)
                        }
                    }
                }
                .padding(.bottom, 50)
            }
        }
        .onReceive(timer) { _ in
            guard isActive else { return }

            if let start = sessionStartDate {
                currentSessionDuration = Date().timeIntervalSince(start)
            }

            let totalSeconds = Int(accumulatedTime + currentSessionDuration)
            if totalSeconds % 4 == 0 {
                // Trigger breathing animation every 4 seconds
                isBreathing.toggle()
                breathScale = isBreathing ? 1.5 : 1.0

                // Haptic feedback
                let generator = UIImpactFeedbackGenerator(style: isBreathing ? .soft : .light)
                generator.impactOccurred()
            }
        }
        .onDisappear {
            timer.upstream.connect().cancel()
        }
    }

    private func toggleSession() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()

        if isActive {
            // Pause
            if let start = sessionStartDate {
                accumulatedTime += Date().timeIntervalSince(start)
            }
            sessionStartDate = nil
            currentSessionDuration = 0
            isActive = false
            breathScale = 1.0
        } else {
            // Start / Resume
            sessionStartDate = Date()
            isActive = true
            isBreathing = false
            breathScale = 1.0 // Reset so the first animation triggers correctly

            // Initial haptic
            let initGenerator = UIImpactFeedbackGenerator(style: .light)
            initGenerator.impactOccurred()
        }
    }

    private func endSession() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)

        if isActive {
            if let start = sessionStartDate {
                accumulatedTime += Date().timeIntervalSince(start)
            }
            isActive = false
            currentSessionDuration = 0
        }

        let totalTime = accumulatedTime
        if totalTime > 0 {
            // We simulate that the session started 'totalTime' seconds ago from now,
            // or simply save the duration to HealthKit
            let end = Date()
            let start = end.addingTimeInterval(-totalTime)

            HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: end) { success, error in
                if success {
                    print("Mindful session saved.")
                } else if let error = error {
                    print("Error saving mindful session: \(error.localizedDescription)")
                }
            }
        }

        dismiss()
    }

    private func timeString(time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

#Preview {
    MindfulnessView()
}
