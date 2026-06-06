import SwiftUI
import HealthKit

struct MindfulnessView: View {
    @Environment(\.presentationMode) var presentationMode

    @State private var isPlaying = false
    @State private var accumulatedTime: TimeInterval = 0
    @State private var sessionStartDate: Date?
    @State private var displayDuration: TimeInterval = 0

    // Animation state
    @State private var isInhaling = false
    @State private var breathScale: CGFloat = 1.0

    // Timer
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            VStack(spacing: 40) {
                // Header
                HStack {
                    Button(action: {
                        stopSessionAndDismiss()
                    }) {
                        Image(systemName: "xmark")
                            .font(.title2)
                            .foregroundColor(.primary)
                            .padding()
                            .background(Color.white.opacity(0.1))
                            .clipShape(Circle())
                    }
                    Spacer()
                }
                .padding(.horizontal)
                .padding(.top, 40)

                Text("Mindfulness")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text(timeString(from: displayDuration))
                    .font(.system(size: 48, weight: .thin, design: .rounded))
                    .monospacedDigit()

                Spacer()

                // Breathing Animation
                ZStack {
                    Circle()
                        .fill(LinearGradient(gradient: Gradient(colors: [Color.purple.opacity(0.5), Color.blue.opacity(0.5)]), startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 200, height: 200)
                        .scaleEffect(breathScale)
                        .animation(isPlaying ? .easeInOut(duration: 4).repeatForever(autoreverses: true) : .easeOut(duration: 1), value: isPlaying)
                        .onChange(of: isPlaying) { playing in
                            if playing {
                                breathScale = 1.5
                                isInhaling = true
                            } else {
                                breathScale = 1.0
                                isInhaling = false
                            }
                        }

                    Text(isPlaying ? (isInhaling ? "Breathe In" : "Breathe Out") : "Ready")
                        .font(.title2)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                }

                Spacer()

                // Controls
                Button(action: {
                    togglePlayPause()
                }) {
                    Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                        .font(.largeTitle)
                        .foregroundColor(.white)
                        .frame(width: 80, height: 80)
                        .background(Theme.accent)
                        .clipShape(Circle())
                        .shadow(color: Theme.accent.opacity(0.5), radius: 10, x: 0, y: 5)
                }
                .padding(.bottom, 60)
            }
        }
        .onReceive(timer) { _ in
            if isPlaying {
                // Update display duration to force UI redraw
                displayDuration = currentDuration()

                // Basic breathing cycle text logic based on time
                let totalSeconds = Int(displayDuration)
                let cycleSeconds = totalSeconds % 8 // 4s inhale, 4s exhale
                if cycleSeconds < 4 {
                    isInhaling = true
                } else {
                    isInhaling = false
                }
            }
        }
        .onDisappear {
            timer.upstream.connect().cancel()
        }
    }

    private func currentDuration() -> TimeInterval {
        if isPlaying, let start = sessionStartDate {
            return accumulatedTime + Date().timeIntervalSince(start)
        }
        return accumulatedTime
    }

    private func togglePlayPause() {
        if isPlaying {
            // Pause
            if let start = sessionStartDate {
                accumulatedTime += Date().timeIntervalSince(start)
            }
            sessionStartDate = nil
            displayDuration = accumulatedTime
        } else {
            // Play
            sessionStartDate = Date()
        }
        isPlaying.toggle()
    }

    private func stopSessionAndDismiss() {
        if isPlaying {
            togglePlayPause() // Pause to update accumulated time
        }

        // Save to HealthKit if session was longer than 1 minute
        if accumulatedTime >= 60 {
            let endDate = Date()
            let startDate = endDate.addingTimeInterval(-accumulatedTime)
            HealthKitManager.shared.saveMindfulSession(startDate: startDate, endDate: endDate) { success, error in
                if success {
                    print("Successfully saved mindful session")
                } else {
                    print("Failed to save mindful session: \(error?.localizedDescription ?? "Unknown error")")
                }
            }
        }

        presentationMode.wrappedValue.dismiss()
    }

    private func timeString(from timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

struct MindfulnessView_Previews: PreviewProvider {
    static var previews: some View {
        MindfulnessView()
    }
}
