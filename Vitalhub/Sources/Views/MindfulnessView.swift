import SwiftUI

struct MindfulnessView: View {
    @Environment(\.dismiss) var dismiss

    @State private var isBreathing = false
    @State private var sessionTime: TimeInterval = 0
    @State private var isSessionActive = false
    @State private var startDate: Date?
    @State private var breathingState: BreathingPhase = .inhale
    @State private var showSummary = false

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    private let haptics = HapticsManager.shared

    enum BreathingPhase {
        case inhale, hold, exhale, holdEmpty

        var text: String {
            switch self {
            case .inhale: return "Breathe In"
            case .hold: return "Hold"
            case .exhale: return "Breathe Out"
            case .holdEmpty: return "Hold"
            }
        }

        var duration: Double {
            switch self {
            case .inhale: return 4.0
            case .hold: return 4.0
            case .exhale: return 4.0
            case .holdEmpty: return 4.0
            }
        }
    }

    var body: some View {
        NavigationView {
            ZStack {
                Theme.background.ignoresSafeArea()

                VStack(spacing: 40) {
                    if !showSummary {
                        // Timer Display
                        Text(timeString(from: sessionTime))
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                            .foregroundColor(.primary)
                            .padding(.top, 40)

                        Spacer()

                        // Breathing Animation
                        ZStack {
                            // Outer Glow
                            Circle()
                                .fill(Color.purple.opacity(0.2))
                                .frame(width: 250, height: 250)
                                .scaleEffect(isBreathing ? 1.5 : 1.0)
                                .opacity(isBreathing ? 0.0 : 1.0)
                                .animation(isSessionActive ? .easeInOut(duration: BreathingPhase.inhale.duration).repeatForever(autoreverses: true) : .default, value: isBreathing)

                            // Middle Ring
                            Circle()
                                .stroke(Color.purple.opacity(0.4), lineWidth: 4)
                                .frame(width: 200, height: 200)
                                .scaleEffect(isBreathing ? 1.2 : 1.0)
                                .animation(isSessionActive ? .easeInOut(duration: BreathingPhase.inhale.duration).repeatForever(autoreverses: true) : .default, value: isBreathing)

                            // Center Circle
                            Circle()
                                .fill(LinearGradient(gradient: Gradient(colors: [Color.purple, Color.blue]), startPoint: .topLeading, endPoint: .bottomTrailing))
                                .frame(width: 150, height: 150)
                                .scaleEffect(isBreathing ? 1.1 : 1.0)
                                .animation(isSessionActive ? .easeInOut(duration: BreathingPhase.inhale.duration).repeatForever(autoreverses: true) : .default, value: isBreathing)
                                .shadow(color: Color.purple.opacity(0.5), radius: 20, x: 0, y: 0)

                            // Breathing Instructions
                            Text(isSessionActive ? breathingState.text : "Ready")
                                .font(.title2)
                                .fontWeight(.medium)
                                .foregroundColor(.white)
                        }

                        Spacer()

                        // Controls
                        HStack(spacing: 30) {
                            Button(action: toggleSession) {
                                Image(systemName: isSessionActive ? "pause.fill" : "play.fill")
                                    .font(.title)
                                    .foregroundColor(.white)
                                    .frame(width: 70, height: 70)
                                    .background(isSessionActive ? Color.orange : Color.green)
                                    .clipShape(Circle())
                                    .shadow(radius: 5)
                            }

                            if sessionTime > 0 {
                                Button(action: finishSession) {
                                    Image(systemName: "stop.fill")
                                        .font(.title)
                                        .foregroundColor(.white)
                                        .frame(width: 70, height: 70)
                                        .background(Color.red)
                                        .clipShape(Circle())
                                        .shadow(radius: 5)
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

                            Text("Session Complete")
                                .font(.title)
                                .fontWeight(.bold)

                            Text("You meditated for \(Int(sessionTime / 60)) minutes and \(Int(sessionTime) % 60) seconds.")
                                .font(.body)
                                .multilineTextAlignment(.center)
                                .foregroundColor(.secondary)

                            Button(action: { dismiss() }) {
                                Text("Done")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.purple)
                                    .cornerRadius(Theme.cornerRadius)
                            }
                            .padding(.top, 30)
                        }
                        .padding()
                        .glassEffect()
                        .padding(30)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray)
                    }
                }
            }
            .onReceive(timer) { _ in
                if isSessionActive {
                    sessionTime += 1
                }
            }
        }
    }

    private func toggleSession() {
        haptics.impact(style: .medium)
        isSessionActive.toggle()

        if isSessionActive {
            if startDate == nil {
                startDate = Date()
            }
            startBreathingCycle()
        } else {
            isBreathing = false
        }
    }

    @State private var currentCycleID = UUID()

    private func startBreathingCycle() {
        guard isSessionActive else { return }

        let cycleID = UUID()
        currentCycleID = cycleID

        isBreathing = true
        breathingState = .inhale
        haptics.impact(style: .soft)

        DispatchQueue.main.asyncAfter(deadline: .now() + BreathingPhase.inhale.duration) {
            guard isSessionActive, self.currentCycleID == cycleID else { return }
            isBreathing = false
            breathingState = .hold
            haptics.impact(style: .light)

            DispatchQueue.main.asyncAfter(deadline: .now() + BreathingPhase.hold.duration) {
                guard isSessionActive, self.currentCycleID == cycleID else { return }
                breathingState = .exhale
                haptics.impact(style: .soft)

                DispatchQueue.main.asyncAfter(deadline: .now() + BreathingPhase.exhale.duration) {
                    guard isSessionActive, self.currentCycleID == cycleID else { return }
                    breathingState = .holdEmpty
                    haptics.impact(style: .light)

                    DispatchQueue.main.asyncAfter(deadline: .now() + BreathingPhase.holdEmpty.duration) {
                        guard isSessionActive, self.currentCycleID == cycleID else { return }
                        self.startBreathingCycle()
                    }
                }
            }
        }
    }

    private func finishSession() {
        haptics.notification(type: .success)
        isSessionActive = false

        if let start = startDate, sessionTime > 0 {
            let end = start.addingTimeInterval(sessionTime)
            HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: end) { success, error in
                if !success, let error = error {
                    print("Error saving mindful session: \(error.localizedDescription)")
                }
            }
        }

        withAnimation {
            showSummary = true
        }
    }

    private func timeString(from timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
