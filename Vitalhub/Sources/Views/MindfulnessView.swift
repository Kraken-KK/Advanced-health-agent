import SwiftUI
import HealthKit

struct MindfulnessView: View {
    @Environment(\.presentationMode) var presentationMode

    @State private var isActive = false
    @State private var isBreathingIn = false
    @State private var breathScale: CGFloat = 1.0
    @State private var timeRemaining = 300 // 5 minutes in seconds
    @State private var timer: Timer?
    @State private var startDate: Date?
    @State private var activeDuration: TimeInterval = 0
    @State private var showCompletion = false

    let breathDuration: TimeInterval = 4.0 // 4 seconds in, 4 seconds out

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            VStack {
                HStack {
                    Button(action: {
                        stopSession()
                        presentationMode.wrappedValue.dismiss()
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

                Text(isActive ? (isBreathingIn ? "Breathe In..." : "Breathe Out...") : "Ready to relax?")
                    .font(.title)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                    .padding(.bottom, 40)
                    .animation(.easeInOut, value: isBreathingIn)

                ZStack {
                    Circle()
                        .fill(Theme.glassGradient)
                        .frame(width: 250, height: 250)
                        .scaleEffect(breathScale)
                        .opacity(isActive ? 1.0 : 0.6)
                        .animation(isActive ? .easeInOut(duration: breathDuration) : .easeOut, value: breathScale)

                    Circle()
                        .stroke(Color.white.opacity(0.5), lineWidth: 2)
                        .frame(width: 250, height: 250)
                        .scaleEffect(breathScale)
                        .animation(isActive ? .easeInOut(duration: breathDuration) : .easeOut, value: breathScale)

                    Text(timeString(time: timeRemaining))
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }

                Spacer()

                Button(action: {
                    toggleSession()
                }) {
                    Text(isActive ? "Pause" : (activeDuration > 0 ? "Resume" : "Start Session"))
                        .font(.headline)
                        .foregroundColor(.black)
                        .frame(width: 200, height: 50)
                        .background(Color.white)
                        .cornerRadius(25)
                        .shadow(radius: 5)
                }
                .padding(.bottom, 50)
            }
        }
        .onDisappear {
            timer?.invalidate()
        }
        .alert(isPresented: $showCompletion) {
            Alert(
                title: Text("Session Complete"),
                message: Text("Great job taking a moment for yourself. Your mindful minutes have been saved to Apple Health."),
                dismissButton: .default(Text("Done")) {
                    presentationMode.wrappedValue.dismiss()
                }
            )
        }
    }

    private func toggleSession() {
        if isActive {
            pauseSession()
        } else {
            startSession()
        }
    }

    private func startSession() {
        isActive = true
        if startDate == nil {
            startDate = Date()
        }

        // Start animation immediately
        isBreathingIn = true
        breathScale = 1.5
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()

        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if timeRemaining > 0 {
                timeRemaining -= 1

                // Toggle breathing phase every breathDuration seconds
                if timeRemaining % Int(breathDuration) == 0 {
                    isBreathingIn.toggle()
                    breathScale = isBreathingIn ? 1.5 : 1.0
                    UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                }
            } else {
                finishSession()
            }
        }
    }

    private func pauseSession() {
        isActive = false
        timer?.invalidate()
        timer = nil
        breathScale = 1.0 // Reset baseline

        // Update accumulated duration and reset startDate for when it resumes
        if let start = startDate {
            activeDuration += Date().timeIntervalSince(start)
            startDate = nil
        }
    }

    private func stopSession() {
        pauseSession()
        // Optional: handle partial session save if needed
    }

    private func finishSession() {
        pauseSession()

        let end = Date()
        let start = end.addingTimeInterval(-activeDuration)

        HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: end) { success, error in
            if success {
                print("Successfully saved mindful session to HealthKit")
            } else if let error = error {
                print("Failed to save mindful session: \(error.localizedDescription)")
            }
            showCompletion = true
        }
    }

    private func timeString(time: Int) -> String {
        let minutes = time / 60
        let seconds = time % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
