import SwiftUI
import HealthKit

struct MindfulnessView: View {
    @Environment(\.presentationMode) var presentationMode

    @State private var isActive: Bool = false
    @State private var isPaused: Bool = false
    @State private var breathScale: CGFloat = 1.0
    @State private var instruction: String = "Ready to breathe?"
    @State private var accumulatedTime: TimeInterval = 0
    @State private var sessionStartDate: Date?
    @State private var cycleStartTime: Date?
    @State private var displayDuration: TimeInterval = 0
    @State private var isBreathingIn: Bool = true

    let timer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()

    // Total cycle is 8 seconds: 4 seconds in, 4 seconds out.
    let cycleDuration: TimeInterval = 4.0

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            VStack {
                HStack {
                    Button(action: {
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .font(.title2)
                            .foregroundColor(.primary)
                            .padding()
                            .background(Circle().fill(Color.white.opacity(0.2)))
                    }
                    Spacer()
                }
                .padding(.horizontal)
                .padding(.top, 40)

                Spacer()

                Text(instruction)
                    .font(.largeTitle)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                    .animation(.easeInOut, value: instruction)

                Spacer()

                ZStack {
                    Circle()
                        .fill(Theme.accent.opacity(0.3))
                        .frame(width: 250, height: 250)
                        .scaleEffect(breathScale)

                    Circle()
                        .fill(Theme.accent.opacity(0.6))
                        .frame(width: 200, height: 200)
                        .scaleEffect(breathScale)

                    Image(systemName: "lungs.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 80, height: 80)
                        .foregroundColor(.white)
                }
                .animation(isActive && !isPaused ? .easeInOut(duration: cycleDuration) : .easeOut(duration: 1.0), value: breathScale)

                Spacer()

                Text(timeString(time: displayDuration))
                    .font(.system(size: 40, weight: .light, design: .rounded))
                    .foregroundColor(.primary)
                    .padding()
                    .glassEffect(opacity: 0.3)

                Spacer()

                HStack(spacing: 30) {
                    if !isActive {
                        Button(action: startSession) {
                            Text("Start")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(width: 140, height: 50)
                                .background(Theme.accent)
                                .cornerRadius(25)
                        }
                    } else {
                        Button(action: togglePause) {
                            Image(systemName: isPaused ? "play.fill" : "pause.fill")
                                .font(.title2)
                                .foregroundColor(.white)
                                .frame(width: 60, height: 60)
                                .background(Color.orange)
                                .clipShape(Circle())
                        }

                        Button(action: endSession) {
                            Text("End")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(width: 140, height: 50)
                                .background(Color.red)
                                .cornerRadius(25)
                        }
                    }
                }
                .padding(.bottom, 50)
            }
        }
        .onReceive(timer) { _ in
            guard isActive, !isPaused, let startDate = sessionStartDate, let cycleStart = cycleStartTime else { return }

            // Update total active display time
            displayDuration = accumulatedTime + Date().timeIntervalSince(startDate)

            // Handle breathing cycle logic
            let elapsedCycle = Date().timeIntervalSince(cycleStart)

            if elapsedCycle >= cycleDuration {
                // Time to switch breathing phase
                cycleStartTime = Date()
                isBreathingIn.toggle()

                // Native Haptic feedback for switching
                let generator = UIImpactFeedbackGenerator(style: .medium)
                generator.prepare()
                generator.impactOccurred()

                if isBreathingIn {
                    instruction = "Breathe In..."
                    breathScale = 1.5
                } else {
                    instruction = "Breathe Out..."
                    breathScale = 1.0
                }
            }
        }
        .onDisappear {
            // Cancel session logic if view dismissed without saving
            isActive = false
            timer.upstream.connect().cancel()
        }
    }

    private func startSession() {
        isActive = true
        isPaused = false
        accumulatedTime = 0
        displayDuration = 0
        sessionStartDate = Date()
        cycleStartTime = Date()
        isBreathingIn = true
        instruction = "Breathe In..."
        breathScale = 1.5

        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }

    private func togglePause() {
        if isPaused {
            // Resume
            isPaused = false
            sessionStartDate = Date() // Reset start date to now
            cycleStartTime = Date()   // Restart cycle

            // Re-apply scale to resume animation
            if isBreathingIn {
                instruction = "Breathe In..."
                breathScale = 1.5
            } else {
                instruction = "Breathe Out..."
                breathScale = 1.0
            }
        } else {
            // Pause
            isPaused = true
            if let start = sessionStartDate {
                accumulatedTime += Date().timeIntervalSince(start)
            }
            sessionStartDate = nil
            cycleStartTime = nil
            instruction = "Paused"
            breathScale = 1.0 // Reset to baseline immediately when paused
        }

        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }

    private func endSession() {
        isActive = false
        if let start = sessionStartDate, !isPaused {
            accumulatedTime += Date().timeIntervalSince(start)
        }

        let totalActiveDuration = accumulatedTime

        if totalActiveDuration > 10 { // Only save if more than 10 seconds of actual meditation
            let endDate = Date()
            let calculatedStartDate = endDate.addingTimeInterval(-totalActiveDuration)
            HealthKitManager.shared.saveMindfulSession(startDate: calculatedStartDate, endDate: endDate) { success, error in
                if success {
                    print("Mindful session saved successfully")
                } else {
                    print("Failed to save mindful session: \(error?.localizedDescription ?? "Unknown error")")
                }
            }
        }

        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)

        presentationMode.wrappedValue.dismiss()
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
