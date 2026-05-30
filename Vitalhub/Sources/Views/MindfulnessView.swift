import SwiftUI
import HealthKit

struct MindfulnessView: View {
    @Environment(\.presentationMode) var presentationMode

    // State
    @State private var isBreathing = false
    @State private var isActive = false
    @State private var showSummary = false

    // Timer and tracking
    @State private var timer: Timer?
    @State private var activeDuration: TimeInterval = 0
    @State private var sessionStartDate: Date?
    @State private var lastTimerUpdate: Date?

    // Animation constants
    private let cycleDuration: Double = 8.0 // 4s in, 4s out
    @State private var breathScale: CGFloat = 1.0
    @State private var cycleCount: Int = 0

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            VStack {
                // Header
                HStack {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .font(.title2)
                            .foregroundColor(.primary)
                            .padding()
                            .background(Circle().fill(Color.white.opacity(0.1)))
                    }
                    Spacer()
                }
                .padding()

                Spacer()

                // Main Breathing UI
                if !showSummary {
                    VStack {
                        Text(isActive ? (isBreathing ? "Breathe In..." : "Breathe Out...") : "Ready to Relax?")
                            .font(.title)
                            .fontWeight(.medium)
                            .foregroundColor(.primary)
                            .padding(.bottom, 40)
                            .animation(.easeInOut, value: isBreathing)
                            .animation(.easeInOut, value: isActive)

                        ZStack {
                            // Outer glowing rings
                            Circle()
                                .fill(Theme.accent.opacity(0.1))
                                .frame(width: 250, height: 250)
                                .scaleEffect(breathScale)

                            Circle()
                                .fill(Theme.accent.opacity(0.2))
                                .frame(width: 200, height: 200)
                                .scaleEffect(breathScale * 0.9)

                            // Center shape
                            Circle()
                                .fill(
                                    LinearGradient(
                                        gradient: Gradient(colors: [Theme.accent, .purple]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 150, height: 150)
                                .shadow(color: Theme.accent.opacity(0.5), radius: 20, x: 0, y: 10)
                                .scaleEffect(breathScale * 0.8)
                        }

                        Text(timeString(from: activeDuration))
                            .font(.system(size: 36, weight: .light, design: .rounded))
                            .padding(.top, 50)
                    }
                    .padding()
                    .modifier(GlassModifier())
                    .padding(.horizontal, 30)

                    Spacer()

                    // Controls
                    HStack(spacing: 30) {
                        if isActive {
                            Button(action: pauseSession) {
                                Image(systemName: "pause.fill")
                                    .font(.title)
                                    .foregroundColor(.white)
                                    .frame(width: 70, height: 70)
                                    .background(Circle().fill(Color.orange))
                                    .shadow(radius: 5)
                            }

                            Button(action: finishSession) {
                                Image(systemName: "stop.fill")
                                    .font(.title)
                                    .foregroundColor(.white)
                                    .frame(width: 70, height: 70)
                                    .background(Circle().fill(Color.red))
                                    .shadow(radius: 5)
                            }
                        } else {
                            Button(action: startSession) {
                                Text(activeDuration > 0 ? "Resume" : "Start")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                    .frame(width: 160, height: 60)
                                    .background(Capsule().fill(Theme.accent))
                                    .shadow(radius: 5)
                            }

                            if activeDuration > 0 {
                                Button(action: finishSession) {
                                    Text("End")
                                        .font(.title2)
                                        .fontWeight(.bold)
                                        .foregroundColor(.white)
                                        .frame(width: 100, height: 60)
                                        .background(Capsule().fill(Color.red))
                                        .shadow(radius: 5)
                                }
                            }
                        }
                    }
                    .padding(.bottom, 50)
                } else {
                    // Summary View
                    VStack(spacing: 20) {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.green)
                            .padding(.bottom, 10)

                        Text("Session Complete")
                            .font(.largeTitle)
                            .fontWeight(.bold)

                        Text("You were mindful for")
                            .font(.title3)
                            .foregroundColor(.secondary)

                        Text(timeString(from: activeDuration))
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                            .foregroundColor(Theme.accent)

                        Text("Data saved to Apple Health.")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                            .padding(.top, 30)

                        Button(action: {
                            dismiss()
                        }) {
                            Text("Done")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Theme.accent)
                                .cornerRadius(15)
                        }
                        .padding(.horizontal, 40)
                        .padding(.top, 20)
                    }
                    .padding()
                    .modifier(GlassModifier())
                    .padding(.horizontal, 30)

                    Spacer()
                }
            }
        }
        .onDisappear {
            timer?.invalidate()
        }
    }

    // MARK: - Logic

    private func startSession() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()

        isActive = true
        lastTimerUpdate = Date()

        if sessionStartDate == nil {
            sessionStartDate = Date()
        }

        // Initial state for animation
        isBreathing = true
        withAnimation(.easeInOut(duration: cycleDuration / 2)) {
            breathScale = 1.5
        }

        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            guard let lastUpdate = lastTimerUpdate else { return }
            let now = Date()
            let delta = now.timeIntervalSince(lastUpdate)
            activeDuration += delta
            lastTimerUpdate = now

            // Handle breathing cycle and haptics
            let newCycleCount = Int(activeDuration / (cycleDuration / 2))
            if newCycleCount > cycleCount {
                cycleCount = newCycleCount
                isBreathing.toggle()

                // Haptic feedback on cycle change
                let generator = UIImpactFeedbackGenerator(style: .light)
                generator.impactOccurred()

                // Trigger animation
                withAnimation(.easeInOut(duration: cycleDuration / 2)) {
                    breathScale = isBreathing ? 1.5 : 1.0
                }
            }
        }
    }

    private func pauseSession() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()

        isActive = false
        timer?.invalidate()
        timer = nil

        withAnimation(.easeOut(duration: 0.5)) {
            breathScale = 1.0
            isBreathing = false
        }
        // Reset cycle tracking so animation works properly on resume
        cycleCount = Int(activeDuration / (cycleDuration / 2))
    }

    private func finishSession() {
        pauseSession()

        // Save to HealthKit
        if activeDuration > 0, let start = sessionStartDate {
            let end = start.addingTimeInterval(activeDuration)
            HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: end) { success, error in
                if success {
                    print("Mindful session saved successfully")
                } else if let error = error {
                    print("Failed to save mindful session: \(error.localizedDescription)")
                }
            }
        }

        withAnimation {
            showSummary = true
        }
    }

    private func dismiss() {
        timer?.invalidate()
        presentationMode.wrappedValue.dismiss()
    }

    private func timeString(from timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
