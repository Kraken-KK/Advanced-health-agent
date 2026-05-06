import SwiftUI

struct MindfulnessView: View {
    @Environment(\.dismiss) var dismiss

    @State private var isBreathing = false
    @State private var timeRemaining: TimeInterval = 60 // Default 1 minute
    @State private var timer: Timer? = nil
    @State private var sessionActive = false
    @State private var sessionCompleted = false
    @State private var selectedDuration: TimeInterval = 60

    // Timer properties
    @State private var startDate: Date?

    let durations: [TimeInterval] = [60, 300, 600] // 1 min, 5 mins, 10 mins

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            VStack {
                HStack {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .font(.title2)
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.white.opacity(0.2))
                            .clipShape(Circle())
                    }
                    Spacer()
                }
                .padding()

                Spacer()

                if sessionCompleted {
                    VStack(spacing: 20) {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.green)

                        Text("Session Complete")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.white)

                        Text("You've successfully completed a \(Int(selectedDuration / 60))-minute mindful session.")
                            .multilineTextAlignment(.center)
                            .foregroundColor(.white.opacity(0.8))
                            .padding(.horizontal)
                    }
                    .padding()
                    .modifier(GlassModifier())
                    .padding()

                } else {
                    // Breathing Animation
                    ZStack {
                        Circle()
                            .fill(Theme.accent.opacity(0.3))
                            .frame(width: 200, height: 200)
                            .scaleEffect(isBreathing ? 1.5 : 1.0)

                        Circle()
                            .fill(Theme.accent.opacity(0.5))
                            .frame(width: 150, height: 150)
                            .scaleEffect(isBreathing ? 1.3 : 1.0)

                        Circle()
                            .fill(Theme.accent)
                            .frame(width: 100, height: 100)

                        Text(sessionActive ? timeString(time: timeRemaining) : "Start")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    }
                    .animation(sessionActive ? .easeInOut(duration: 4.0).repeatForever(autoreverses: true) : .easeOut(duration: 1.0), value: isBreathing)
                    .onTapGesture {
                        if !sessionActive {
                            startSession()
                        }
                    }

                    Spacer()

                    if !sessionActive {
                        VStack {
                            Text("Duration")
                                .font(.headline)
                                .foregroundColor(.white)

                            HStack(spacing: 20) {
                                ForEach(durations, id: \.self) { duration in
                                    Button(action: {
                                        selectedDuration = duration
                                        timeRemaining = duration
                                    }) {
                                        Text("\(Int(duration / 60)) min")
                                            .fontWeight(.bold)
                                            .foregroundColor(selectedDuration == duration ? Theme.background : .white)
                                            .padding(.vertical, 10)
                                            .padding(.horizontal, 20)
                                            .background(selectedDuration == duration ? .white : Color.white.opacity(0.2))
                                            .cornerRadius(20)
                                    }
                                }
                            }
                        }
                        .padding()
                        .modifier(GlassModifier())
                        .padding(.horizontal)
                    } else {
                        Button(action: stopSession) {
                            Text("End Session")
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.red.opacity(0.8))
                                .cornerRadius(15)
                        }
                        .padding(.horizontal)
                    }
                }

                Spacer()
            }
        }
        .onDisappear {
            timer?.invalidate()
        }
    }

    private func startSession() {
        sessionActive = true
        isBreathing = true
        startDate = Date()

        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            guard let start = startDate else { return }

            let elapsed = Date().timeIntervalSince(start)
            timeRemaining = selectedDuration - elapsed

            if timeRemaining <= 0 {
                completeSession()
            }
        }
    }

    private func stopSession() {
        timer?.invalidate()
        sessionActive = false
        isBreathing = false
        timeRemaining = selectedDuration
    }

    private func completeSession() {
        timer?.invalidate()
        sessionActive = false
        isBreathing = false
        sessionCompleted = true

        // Save to HealthKit
        if let start = startDate {
            HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: Date()) { success, error in
                if !success, let error = error {
                    print("Failed to save mindful session: \(error.localizedDescription)")
                }
            }
        }
    }

    private func timeString(time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
