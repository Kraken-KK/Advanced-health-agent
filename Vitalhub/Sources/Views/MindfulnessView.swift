import SwiftUI

struct MindfulnessView: View {
    @Environment(\.presentationMode) var presentationMode

    @State private var isBreathing = false
    @State private var breathScale: CGFloat = 1.0
    @State private var timeRemaining: Int = 60
    @State private var sessionDuration: Int = 60
    @State private var startDate: Date? = nil
    @State private var accumulatedTime: TimeInterval = 0
    @State private var textPhase: String = "Breathe In"

    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    // Configurable
    let breathInDuration: Double = 4.0
    let holdDuration: Double = 2.0 // Not used visually but conceptually
    let breathOutDuration: Double = 4.0

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack {
                HStack {
                    Button(action: {
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    .padding()
                    Spacer()
                }

                Spacer()

                // Central Breathing Animation
                ZStack {
                    Circle()
                        .fill(LinearGradient(gradient: Gradient(colors: [Theme.accent.opacity(0.6), Theme.primary.opacity(0.8)]), startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 200, height: 200)
                        .scaleEffect(breathScale)
                        .animation(isBreathing ? Animation.easeInOut(duration: breathInDuration).repeatForever(autoreverses: true) : .easeInOut, value: breathScale)

                    Circle()
                        .stroke(Color.white.opacity(0.3), lineWidth: 2)
                        .frame(width: 280, height: 280)

                    if isBreathing {
                        Text(textPhase)
                            .font(.title2)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                            .transition(.opacity)
                    } else {
                        Image(systemName: "brain.head.profile")
                            .font(.system(size: 60))
                            .foregroundColor(.white)
                    }
                }

                Spacer()

                // Controls
                VStack(spacing: 30) {
                    Text("\(timeRemaining)s")
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .foregroundColor(.white)

                    Button(action: toggleSession) {
                        Text(isBreathing ? "Pause" : (accumulatedTime == 0 && startDate == nil ? "Start" : "Resume"))
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.vertical, 15)
                            .padding(.horizontal, 40)
                            .background(isBreathing ? Color.red.opacity(0.8) : Theme.accent)
                            .cornerRadius(25)
                            .shadow(color: Theme.accent.opacity(0.3), radius: 10, x: 0, y: 5)
                    }
                }
                .padding(.bottom, 60)
            }
        }
        .onReceive(timer) { _ in
            guard isBreathing else { return }

            if timeRemaining > 0 {
                timeRemaining -= 1

                // Phase toggling based on time remaining modulo total breath cycle
                // Total cycle = breathIn (4) + breathOut (4) = 8
                let cycleTime = Double(sessionDuration - timeRemaining).truncatingRemainder(dividingBy: breathInDuration + breathOutDuration)
                if cycleTime < breathInDuration {
                    if textPhase != "Breathe In" {
                        textPhase = "Breathe In"
                        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                    }
                } else {
                     if textPhase != "Breathe Out" {
                        textPhase = "Breathe Out"
                        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                    }
                }

            } else {
                finishSession()
            }
        }
    }

    private func toggleSession() {
        if isBreathing {
            // Pause
            isBreathing = false
            breathScale = 1.0 // Reset baseline
            if let start = startDate {
                accumulatedTime += Date().timeIntervalSince(start)
            }
            startDate = nil
        } else {
            // Start / Resume
            isBreathing = true
            startDate = Date()
            textPhase = "Breathe In"
            UIImpactFeedbackGenerator(style: .soft).impactOccurred()

            // Give a slight delay before animating to ensure the state update propagates
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                if isBreathing {
                     breathScale = 1.5
                }
            }
        }
    }

    private func finishSession() {
        isBreathing = false
        breathScale = 1.0

        if let start = startDate {
            accumulatedTime += Date().timeIntervalSince(start)
        }
        startDate = nil

        if accumulatedTime > 0 {
            let endDate = Date()
            let finalStartDate = endDate.addingTimeInterval(-accumulatedTime)

            HealthKitManager.shared.saveMindfulSession(startDate: finalStartDate, endDate: endDate) { success, error in
                if success {
                    print("Mindful session saved successfully")
                } else if let error = error {
                    print("Failed to save mindful session: \(error.localizedDescription)")
                }
            }
        }

        // Reset for next time or dismiss
        presentationMode.wrappedValue.dismiss()
    }
}
