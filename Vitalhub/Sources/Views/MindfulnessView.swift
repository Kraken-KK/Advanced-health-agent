import SwiftUI
import HealthKit

struct MindfulnessView: View {
    @Environment(\.presentationMode) var presentationMode

    @State private var isActive: Bool = false
    @State private var isBreathingIn: Bool = false
    @State private var breathScale: CGFloat = 1.0
    @State private var accumulatedDuration: TimeInterval = 0.0
    @State private var sessionStartDate: Date?

    @State private var hapticGenerator: UIImpactFeedbackGenerator? = nil

    private let breathDuration: TimeInterval = 4.0
    private let timer = Timer.publish(every: 1.0, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            VStack(spacing: 40) {
                // Header
                HStack {
                    Button(action: endSession) {
                        Image(systemName: "xmark")
                            .font(.title2)
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.black.opacity(0.3))
                            .clipShape(Circle())
                    }
                    Spacer()
                }
                .padding()

                Spacer()

                // Breathing Animation
                ZStack {
                    Circle()
                        .fill(Theme.accent.opacity(0.3))
                        .frame(width: 200, height: 200)
                        .scaleEffect(breathScale)
                        .animation(isActive ? .easeInOut(duration: breathDuration).repeatForever(autoreverses: true) : .easeOut(duration: 1.0), value: breathScale)

                    Circle()
                        .fill(Theme.accent.opacity(0.5))
                        .frame(width: 150, height: 150)
                        .scaleEffect(breathScale * 0.9)
                        .animation(isActive ? .easeInOut(duration: breathDuration).repeatForever(autoreverses: true) : .easeOut(duration: 1.0), value: breathScale)

                    Text(isActive ? (isBreathingIn ? "Breathe In" : "Breathe Out") : "Ready")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .animation(.easeInOut, value: isBreathingIn)
                }

                Spacer()

                // Controls
                VStack(spacing: 20) {
                    Text(timeString(from: accumulatedDuration + currentSessionDuration))
                        .font(.system(size: 40, weight: .light, design: .monospaced))
                        .foregroundColor(.white)

                    Button(action: toggleSession) {
                        Text(isActive ? "Pause" : (accumulatedDuration > 0 ? "Resume" : "Start"))
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(width: 200, height: 50)
                            .background(isActive ? Color.orange : Theme.accent)
                            .cornerRadius(25)
                            .shadow(radius: 5)
                    }
                }
                .padding(.bottom, 50)
            }
        }
        .onAppear {
            hapticGenerator = UIImpactFeedbackGenerator(style: .soft)
            hapticGenerator?.prepare()
        }
        .onDisappear {
            timer.upstream.connect().cancel()
        }
        .onReceive(timer) { _ in
            guard isActive else { return }

            // Haptic feedback every breath cycle
            let elapsed = currentSessionDuration
            let cyclePhase = elapsed.truncatingRemainder(dividingBy: breathDuration * 2)

            if cyclePhase < 1.0 && !isBreathingIn {
                isBreathingIn = true
                hapticGenerator?.impactOccurred()
            } else if cyclePhase >= breathDuration && cyclePhase < breathDuration + 1.0 && isBreathingIn {
                isBreathingIn = false
                hapticGenerator?.impactOccurred()
            }
        }
    }

    private var currentSessionDuration: TimeInterval {
        guard let start = sessionStartDate else { return 0 }
        return Date().timeIntervalSince(start)
    }

    private func toggleSession() {
        if isActive {
            // Pause
            accumulatedDuration += currentSessionDuration
            sessionStartDate = nil
            isActive = false
            breathScale = 1.0 // Reset scale to stop animation cleanly
        } else {
            // Start/Resume
            sessionStartDate = Date()
            isActive = true
            isBreathingIn = true
            breathScale = 1.5 // Trigger animation
        }
    }

    private func endSession() {
        if isActive {
            accumulatedDuration += currentSessionDuration
        }
        isActive = false

        if accumulatedDuration > 0 {
            let endDate = Date()
            let startDate = endDate.addingTimeInterval(-accumulatedDuration)
            HealthKitManager.shared.saveMindfulSession(startDate: startDate, endDate: endDate) { _, _ in
                // Handled in HealthKitManager
            }
        }

        presentationMode.wrappedValue.dismiss()
    }

    private func timeString(from interval: TimeInterval) -> String {
        let minutes = Int(interval) / 60
        let seconds = Int(interval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
