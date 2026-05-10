import SwiftUI

struct MindfulnessView: View {
    @Environment(\.dismiss) var dismiss

    @State private var isActive = false
    @State private var timeRemaining = 300 // 5 minutes default
    @State private var selectedDuration = 300
    @State private var breathPhase = "Inhale"
    @State private var scale: CGFloat = 1.0
    @State private var sessionStartDate: Date?
    @State private var targetEndDate: Date?
    @State private var showSummary = false
    @State private var cycleID = UUID()
    @State private var timer: Timer?

    let durations = [60, 180, 300, 600] // 1, 3, 5, 10 mins

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            if showSummary {
                summaryView
            } else {
                sessionView
            }
        }
        .onDisappear {
            endSession()
        }
    }

    private var sessionView: some View {
        VStack(spacing: 40) {
            // Header
            HStack {
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark")
                        .font(.title2)
                        .foregroundColor(.primary)
                }
                Spacer()
                Text("Mindfulness")
                    .font(.headline)
                Spacer()
                // Placeholder to balance
                Image(systemName: "xmark").opacity(0)
            }
            .padding()

            // Timer Display
            Text(timeString(time: timeRemaining))
                .font(.system(size: 64, weight: .light, design: .rounded))
                .monospacedDigit()
                .padding(.top)

            Spacer()

            // Breathing Animation
            ZStack {
                Circle()
                    .fill(Theme.glassGradient)
                    .frame(width: 250, height: 250)
                    .scaleEffect(scale)
                    .animation(isActive ? .easeInOut(duration: 4.0) : .easeOut(duration: 1.0), value: scale)

                Circle()
                    .stroke(Theme.primary.opacity(0.3), lineWidth: 2)
                    .frame(width: 250, height: 250)
                    .scaleEffect(scale)
                    .animation(isActive ? .easeInOut(duration: 4.0) : .easeOut(duration: 1.0), value: scale)

                Text(isActive ? breathPhase : "Ready")
                    .font(.title)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
            }

            Spacer()

            // Controls
            if !isActive {
                // Duration Picker
                Picker("Duration", selection: $selectedDuration) {
                    ForEach(durations, id: \.self) { duration in
                        Text("\(duration / 60) min").tag(duration)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .onChange(of: selectedDuration) { newValue in
                    timeRemaining = newValue
                }

                Button(action: startSession) {
                    Text("Start")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Theme.primary)
                        .cornerRadius(Theme.cornerRadius)
                }
                .padding(.horizontal)
            } else {
                Button(action: endSession) {
                    Text("End Session")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red)
                        .cornerRadius(Theme.cornerRadius)
                }
                .padding(.horizontal)
            }
        }
    }

    private var summaryView: some View {
        VStack(spacing: 30) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.green)

            Text("Session Complete")
                .font(.largeTitle)
                .fontWeight(.bold)

            VStack(spacing: 10) {
                Text("Mindful Minutes")
                    .font(.headline)
                    .foregroundColor(.secondary)
                Text("\(selectedDuration / 60)")
                    .font(.system(size: 48, weight: .semibold, design: .rounded))
            }
            .padding()
            .modifier(GlassModifier())

            Text("Your session has been saved to Apple Health.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Button(action: { dismiss() }) {
                Text("Done")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Theme.primary)
                    .cornerRadius(Theme.cornerRadius)
            }
            .padding(.horizontal)
            .padding(.top, 20)
        }
        .padding()
    }

    // Methods
    private func startSession() {
        isActive = true
        sessionStartDate = Date()
        targetEndDate = Date().addingTimeInterval(TimeInterval(selectedDuration))
        timeRemaining = selectedDuration

        cycleID = UUID()
        runBreathingCycle(id: cycleID)

        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            guard let end = targetEndDate else { return }
            let remaining = Int(end.timeIntervalSince(Date()))

            if remaining > 0 {
                timeRemaining = remaining
            } else {
                completeSession()
            }
        }
    }

    private func runBreathingCycle(id: UUID) {
        guard isActive, id == cycleID else { return }

        // Inhale
        breathPhase = "Inhale"
        scale = 1.5
        HapticsManager.shared.impact(style: .light)

        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
            guard self.isActive, id == self.cycleID else { return }

            // Hold
            self.breathPhase = "Hold"
            HapticsManager.shared.impact(style: .medium)

            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                guard self.isActive, id == self.cycleID else { return }

                // Exhale
                self.breathPhase = "Exhale"
                self.scale = 1.0
                HapticsManager.shared.impact(style: .light)

                DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
                    guard self.isActive, id == self.cycleID else { return }
                    self.runBreathingCycle(id: id)
                }
            }
        }
    }

    private func endSession() {
        isActive = false
        timer?.invalidate()
        timer = nil
        scale = 1.0
        breathPhase = "Inhale"
        cycleID = UUID() // invalidate pending async blocks
    }

    private func completeSession() {
        endSession()
        HapticsManager.shared.notification(type: .success)

        if let start = sessionStartDate {
            let end = Date()
            HealthKitManager.shared.saveMindfulSession(startDate: start, endDate: end) { success, _ in
                DispatchQueue.main.async {
                    if success {
                        showSummary = true
                    } else {
                        dismiss()
                    }
                }
            }
        } else {
            dismiss()
        }
    }

    private func timeString(time: Int) -> String {
        let minutes = time / 60
        let seconds = time % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

// Ensure GlassModifier is used appropriately if not already defined globally, but since it is available in vitalhub:
// Assume GlassModifier exists, otherwise use Theme.glassGradient and background styling
