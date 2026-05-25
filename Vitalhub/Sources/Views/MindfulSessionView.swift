import SwiftUI

struct MindfulSessionView: View {
    @Environment(\.dismiss) var dismiss
    @State private var isActive: Bool = false
    @State private var elapsedTime: TimeInterval = 0
    @State private var startDate: Date?
    @State private var timer: Timer?
    @State private var lastHapticCycle: Int = 0

    private let breathingDuration: TimeInterval = 4.0 // 4 seconds in, 4 seconds out

    var body: some View {
        ZStack {
            Theme.background
                .ignoresSafeArea()

            VStack(spacing: 40) {
                // Header
                HStack {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    Spacer()
                    Text("Mindfulness")
                        .font(.headline)
                        .foregroundColor(.white)
                    Spacer()
                    // Placeholder to balance the xmark
                    Image(systemName: "xmark.circle.fill")
                        .font(.title)
                        .foregroundColor(.clear)
                }
                .padding()

                Spacer()

                // Breathing Animation Circle
                ZStack {
                    Circle()
                        .fill(Theme.glassGradient)
                        .frame(width: 200, height: 200)
                        .scaleEffect(isActive ? 1.5 : 1.0)
                        .animation(isActive ? .easeInOut(duration: breathingDuration).repeatForever(autoreverses: true) : .easeOut(duration: 1.0), value: isActive)
                        .opacity(isActive ? 0.8 : 0.4)

                    Circle()
                        .fill(Theme.darkGlassGradient)
                        .frame(width: 150, height: 150)

                    Text(isActive ? "Breathe..." : "Ready?")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }

                Spacer()

                // Timer Display
                Text(timeString(from: elapsedTime))
                    .font(.system(size: 48, weight: .light, design: .monospaced))
                    .foregroundColor(.white)

                // Start/Stop Button
                Button(action: {
                    toggleSession()
                }) {
                    Text(isActive ? "End Session" : "Start")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.vertical, 15)
                        .padding(.horizontal, 40)
                        .background(isActive ? Color.red.opacity(0.8) : Color.blue.opacity(0.8))
                        .clipShape(Capsule())
                }
                .padding(.bottom, 50)
            }
        }
        .onDisappear {
            stopSession()
        }
    }

    private func toggleSession() {
        if isActive {
            stopSession()
        } else {
            startSession()
        }
    }

    private func startSession() {
        isActive = true
        startDate = Date()
        elapsedTime = 0
        lastHapticCycle = 0

        // Initial haptic
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()

        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            guard let start = startDate else { return }
            let currentElapsed = Date().timeIntervalSince(start)
            elapsedTime = currentElapsed

            // Calculate haptic cycles based on total elapsed time divided by breathing duration
            let currentCycle = Int(currentElapsed / breathingDuration)
            if currentCycle > lastHapticCycle {
                lastHapticCycle = currentCycle
                let feedbackGenerator = UIImpactFeedbackGenerator(style: .light)
                feedbackGenerator.impactOccurred()
            }
        }
    }

    private func stopSession() {
        guard isActive else { return }

        isActive = false
        timer?.invalidate()
        timer = nil

        let generator = UIImpactFeedbackGenerator(style: .heavy)
        generator.impactOccurred()

        if let start = startDate, elapsedTime > 10 { // Only save if more than 10 seconds
            let end = Date()
            HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: end) { success, error in
                if success {
                    print("Mindful session saved successfully")
                } else if let error = error {
                    print("Failed to save mindful session: \(error.localizedDescription)")
                }
            }
        }
        startDate = nil
    }

    private func timeString(from timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
