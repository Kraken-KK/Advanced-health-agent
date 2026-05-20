import Foundation
import Combine

class MindfulnessViewModel: ObservableObject {
    @Published var isActive: Bool = false
    @Published var timeRemaining: Int = 0
    @Published var breathingPhase: String = "Ready"
    @Published var sessionDuration: Int = 60 // Default 1 minute

    private var timer: Timer?
    private var phaseTimer: Timer?
    private var sessionStartDate: Date?

    // Breathing phases: 4 seconds in, 7 seconds hold, 8 seconds out (4-7-8 method)
    // Or a simpler box breathing: 4 in, 4 hold, 4 out, 4 hold
    // Let's go with a simple 4s in, 4s out for a smooth continuous circle animation

    func startSession() {
        guard !isActive else { return }

        isActive = true
        timeRemaining = sessionDuration
        sessionStartDate = Date()

        startTimers()
    }

    func stopSession() {
        guard isActive else { return }

        isActive = false
        timer?.invalidate()
        phaseTimer?.invalidate()
        breathingPhase = "Ready"

        // Let the View handle saving via HealthKit to keep VM decoupled from HealthKit specifics if possible,
        // or handle here if preferred. In this plan, the View will call the saving function.
    }

    private func startTimers() {
        // Main countdown timer
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }

            if self.timeRemaining > 0 {
                self.timeRemaining -= 1
            } else {
                self.stopSession() // Automatically stop when time is up
            }
        }

        // Breathing phase timer (simulating a 4 second in, 4 second out cycle)
        updateBreathingPhase()
        phaseTimer = Timer.scheduledTimer(withTimeInterval: 4.0, repeats: true) { [weak self] _ in
            self?.updateBreathingPhase()
        }
    }

    private func updateBreathingPhase() {
        if breathingPhase == "Breathe In" {
            breathingPhase = "Breathe Out"
        } else {
            breathingPhase = "Breathe In"
        }
    }

    var sessionStartTime: Date? {
        return sessionStartDate
    }
}
