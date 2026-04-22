import SwiftUI
import HealthKit

struct MindfulnessView: View {
    @State private var isAnimating = false
    @State private var isSessionActive = false
    @State private var timeRemaining = 60
    @State private var selectedDuration = 1 // Minutes
    @State private var timer: Timer?
    @State private var sessionStartDate: Date?
    @State private var targetEndDate: Date?
    @State private var isSaving = false
    @State private var showingSaveAlert = false

    let durations = [1, 3, 5, 10, 15, 20]

    var body: some View {
        NavigationView {
            ZStack {
                Theme.background.edgesIgnoringSafeArea(.all)

                VStack(spacing: 40) {
                    Text("Mindfulness")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .padding(.top, 20)

                    Spacer()

                    // Breathing Animation
                    ZStack {
                        Circle()
                            .fill(Theme.glassGradient)
                            .frame(width: 250, height: 250)
                            .scaleEffect(isAnimating ? 1.5 : 1.0)
                            .blur(radius: isAnimating ? 20 : 0)
                            .opacity(isAnimating ? 0.4 : 0.8)
                            .animation(isSessionActive ? Animation.easeInOut(duration: 4.0).repeatForever(autoreverses: true) : .default, value: isAnimating)

                        Circle()
                            .fill(Theme.primary.opacity(0.3))
                            .frame(width: 200, height: 200)
                            .scaleEffect(isAnimating ? 1.2 : 0.8)
                            .blur(radius: isAnimating ? 10 : 0)
                            .animation(isSessionActive ? Animation.easeInOut(duration: 4.0).repeatForever(autoreverses: true) : .default, value: isAnimating)

                        Text(timeString(time: timeRemaining))
                            .font(.system(size: 48, weight: .thin, design: .rounded))
                            .foregroundColor(.white)
                    }

                    Spacer()

                    if !isSessionActive {
                        VStack(spacing: 20) {
                            Text("Select Duration")
                                .font(.headline)
                                .foregroundColor(.white)

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 15) {
                                    ForEach(durations, id: \.self) { duration in
                                        Button(action: {
                                            selectedDuration = duration
                                            timeRemaining = duration * 60
                                        }) {
                                            Text("\(duration) min")
                                                .font(.subheadline)
                                                .fontWeight(.semibold)
                                                .foregroundColor(.white)
                                                .padding(.vertical, 10)
                                                .padding(.horizontal, 20)
                                                .background(
                                                    selectedDuration == duration ? Theme.primary : Color.white.opacity(0.1)
                                                )
                                                .cornerRadius(20)
                                        }
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                        .modifier(GlassModifier())
                        .padding(.horizontal)
                    } else {
                        Text((timeRemaining % 8 >= 4) ? "Breathe In..." : "Breathe Out...")
                            .font(.title2)
                            .foregroundColor(.white.opacity(0.8))
                            .animation(.easeInOut, value: timeRemaining)
                    }

                    // Control Button
                    Button(action: {
                        if isSessionActive {
                            stopSession()
                        } else {
                            startSession()
                        }
                    }) {
                        Text(isSessionActive ? "End Session" : "Start Session")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(isSessionActive ? Color.red.opacity(0.8) : Theme.primary)
                            .cornerRadius(15)
                    }
                    .padding(.horizontal, 30)
                    .padding(.bottom, 30)
                }
            }
            .onDisappear {
                stopSession()
            }
            .alert(isPresented: $showingSaveAlert) {
                Alert(
                    title: Text("Session Saved"),
                    message: Text("Your mindful session has been successfully logged to HealthKit."),
                    dismissButton: .default(Text("OK"))
                )
            }
        }
    }

    private func startSession() {
        let durationInSeconds = selectedDuration * 60
        timeRemaining = durationInSeconds
        sessionStartDate = Date()
        targetEndDate = Date().addingTimeInterval(TimeInterval(durationInSeconds))

        isSessionActive = true
        isAnimating = true

        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            updateTime()
        }
    }

    private func stopSession() {
        timer?.invalidate()
        timer = nil
        isSessionActive = false
        isAnimating = false

        if let start = sessionStartDate {
            // Only save if more than 30 seconds have passed
            let duration = Date().timeIntervalSince(start)
            if duration > 30 {
                saveSessionToHealthKit(start: start, end: Date())
            }
        }

        // Reset state
        sessionStartDate = nil
        targetEndDate = nil
        timeRemaining = selectedDuration * 60
    }

    private func updateTime() {
        guard let target = targetEndDate else { return }
        let remaining = target.timeIntervalSince(Date())

        if remaining <= 0 {
            stopSession()
        } else {
            timeRemaining = Int(remaining)
        }
    }

    private func saveSessionToHealthKit(start: Date, end: Date) {
        isSaving = true
        HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: end) { success, error in
            isSaving = false
            if success {
                showingSaveAlert = true
            } else if let error = error {
                print("Error saving mindful session: \(error.localizedDescription)")
            }
        }
    }

    private func timeString(time: Int) -> String {
        let minutes = time / 60
        let seconds = time % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
