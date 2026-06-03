import SwiftUI
import HealthKit

struct MindfulnessView: View {
    @Environment(\.presentationMode) var presentationMode
    @ObservedObject var healthKitManager = HealthKitManager.shared

    @State private var isActive = false
    @State private var isPaused = false
    @State private var breathScale: CGFloat = 1.0
    @State private var sessionStartDate: Date?
    @State private var accumulatedDuration: TimeInterval = 0
    @State private var displayedTime: TimeInterval = 0
    @State private var timer: Timer?
    @State private var animationTimer: Timer?
    @State private var hapticCycleCount: Int = 0

    let breathDuration: TimeInterval = 4.0

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            VStack(spacing: 40) {
                // Header
                HStack {
                    Button(action: endSession) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.gray)
                    }
                    Spacer()
                    Text("Mindfulness")
                        .font(.headline)
                    Spacer()
                    // Invisible spacer for balance
                    Image(systemName: "xmark.circle.fill")
                        .font(.title)
                        .foregroundColor(.clear)
                }
                .padding()

                Spacer()

                // Breathing Animation Circle
                ZStack {
                    Circle()
                        .fill(LinearGradient(gradient: Gradient(colors: [Color.purple.opacity(0.3), Color.blue.opacity(0.3)]), startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 200, height: 200)
                        .scaleEffect(breathScale)

                    Circle()
                        .stroke(Color.white.opacity(0.5), lineWidth: 2)
                        .frame(width: 200, height: 200)
                        .scaleEffect(breathScale)

                    Text(isActive && !isPaused ? (breathScale > 1.2 ? "Exhale" : "Inhale") : "Ready")
                        .font(.title2)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                }

                Spacer()

                // Timer Display
                Text(timeString(time: displayedTime))
                    .font(.system(size: 48, weight: .light, design: .monospaced))
                    .foregroundColor(.primary)

                // Controls
                HStack(spacing: 30) {
                    if !isActive {
                        Button(action: startSession) {
                            Text("Start")
                                .font(.title3)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .padding(.horizontal, 40)
                                .padding(.vertical, 15)
                                .background(Color.purple)
                                .cornerRadius(25)
                        }
                    } else {
                        Button(action: togglePause) {
                            Image(systemName: isPaused ? "play.fill" : "pause.fill")
                                .font(.title)
                                .foregroundColor(.white)
                                .padding(20)
                                .background(Color.orange)
                                .clipShape(Circle())
                        }

                        Button(action: endSession) {
                            Image(systemName: "stop.fill")
                                .font(.title)
                                .foregroundColor(.white)
                                .padding(20)
                                .background(Color.red)
                                .clipShape(Circle())
                        }
                    }
                }
                .padding(.bottom, 50)
            }
        }
        .onDisappear {
            timer?.invalidate()
            animationTimer?.invalidate()
        }
    }

    private func startSession() {
        isActive = true
        isPaused = false
        sessionStartDate = Date()
        startTimers()
    }

    private func togglePause() {
        isPaused.toggle()
        if isPaused {
            // Append current chunk to accumulated duration
            if let start = sessionStartDate {
                accumulatedDuration += Date().timeIntervalSince(start)
            }
            sessionStartDate = nil
            timer?.invalidate()
            animationTimer?.invalidate()

            // Reset breath scale base
            withAnimation(.easeInOut(duration: 0.5)) {
                breathScale = 1.0
            }
        } else {
            sessionStartDate = Date()
            startTimers()
        }
    }

    private func endSession() {
        if isActive {
            if !isPaused, let start = sessionStartDate {
                accumulatedDuration += Date().timeIntervalSince(start)
            }

            // Save to HealthKit
            if accumulatedDuration > 60 { // Minimum 1 minute to save
                let endDate = Date()
                let startDate = endDate.addingTimeInterval(-accumulatedDuration)
                healthKitManager.saveMindfulSession(startDate: startDate, endDate: endDate) { success, error in
                    if success {
                        print("Mindful session saved.")
                    } else {
                        print("Failed to save mindful session: \(String(describing: error))")
                    }
                }
            }
        }

        timer?.invalidate()
        animationTimer?.invalidate()
        isActive = false
        presentationMode.wrappedValue.dismiss()
    }

    private func startTimers() {
        timer?.invalidate()
        animationTimer?.invalidate()

        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            if let start = sessionStartDate {
                displayedTime = accumulatedDuration + Date().timeIntervalSince(start)
            }
        }

        // Initial trigger
        triggerBreathAnimation()

        animationTimer = Timer.scheduledTimer(withTimeInterval: breathDuration, repeats: true) { _ in
            triggerBreathAnimation()
        }
    }

    private func triggerBreathAnimation() {
        let isExpanding = breathScale <= 1.0

        // Haptic Feedback
        let generator = UIImpactFeedbackGenerator(style: isExpanding ? .soft : .light)
        generator.prepare()
        generator.impactOccurred()

        withAnimation(.easeInOut(duration: breathDuration)) {
            breathScale = isExpanding ? 1.5 : 1.0
        }
    }

    private func timeString(time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
