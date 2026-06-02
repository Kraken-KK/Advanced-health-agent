import SwiftUI
import HealthKit

struct MindfulnessView: View {
    @Environment(\.presentationMode) var presentationMode

    // Total accumulated duration from previous start/pause cycles
    @State private var accumulatedDuration: TimeInterval = 0
    // The timestamp when the current active segment started
    @State private var currentSegmentStartDate: Date? = nil
    // The duration to display on the screen
    @State private var displayDuration: TimeInterval = 0

    @State private var timer: Timer? = nil
    @State private var isActive: Bool = false
    @State private var breathScale: CGFloat = 1.0
    @State private var isShowingSaveAlert: Bool = false

    var body: some View {
        ZStack {
            Theme.background.edgesIgnoringSafeArea(.all)

            VStack(spacing: 40) {
                // Header
                HStack {
                    Button(action: {
                        endSession(save: false)
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .font(.title2)
                            .foregroundColor(.gray)
                    }
                    Spacer()
                    Text("Mindfulness")
                        .font(.title2)
                        .fontWeight(.bold)
                    Spacer()
                    // Invisible spacer for centering
                    Image(systemName: "xmark")
                        .font(.title2)
                        .foregroundColor(.clear)
                }
                .padding()

                Spacer()

                // Breathing Animation
                ZStack {
                    Circle()
                        .fill(LinearGradient(gradient: Gradient(colors: [Color.purple.opacity(0.5), Color.blue.opacity(0.5)]), startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 200, height: 200)
                        .scaleEffect(breathScale)
                        .animation(isActive ? .easeInOut(duration: 4.0).repeatForever(autoreverses: true) : .easeOut(duration: 1.0), value: isActive)

                    Circle()
                        .fill(LinearGradient(gradient: Gradient(colors: [Color.purple.opacity(0.8), Color.blue.opacity(0.8)]), startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 150, height: 150)
                        .scaleEffect(breathScale)
                        .animation(isActive ? .easeInOut(duration: 4.0).repeatForever(autoreverses: true) : .easeOut(duration: 1.0), value: isActive)

                    Text(isActive ? "Breathe" : "Ready")
                        .font(.title)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                }

                Spacer()

                // Timer
                Text(timeString(from: displayDuration))
                    .font(.system(size: 60, weight: .light, design: .monospaced))
                    .padding()

                // Controls
                HStack(spacing: 30) {
                    Button(action: toggleSession) {
                        Text(isActive ? "Pause" : (accumulatedDuration > 0 || currentSegmentStartDate != nil ? "Resume" : "Start"))
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(width: 120, height: 50)
                            .background(isActive ? Color.orange : Color.purple)
                            .cornerRadius(25)
                            .shadow(radius: 5)
                    }

                    if accumulatedDuration > 0 || currentSegmentStartDate != nil {
                        Button(action: {
                            isShowingSaveAlert = true
                        }) {
                            Text("End")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(width: 120, height: 50)
                                .background(Color.red)
                                .cornerRadius(25)
                                .shadow(radius: 5)
                        }
                    }
                }
                .padding(.bottom, 50)
            }
        }
        .onDisappear {
            timer?.invalidate()
        }
        .alert(isPresented: $isShowingSaveAlert) {
            Alert(
                title: Text("End Session"),
                message: Text("Do you want to save this session to Apple Health?"),
                primaryButton: .default(Text("Save")) {
                    endSession(save: true)
                    presentationMode.wrappedValue.dismiss()
                },
                secondaryButton: .destructive(Text("Don't Save")) {
                    endSession(save: false)
                    presentationMode.wrappedValue.dismiss()
                }
            )
        }
    }

    private func toggleSession() {
        if isActive {
            // Pause
            isActive = false
            timer?.invalidate()
            timer = nil

            if let start = currentSegmentStartDate {
                accumulatedDuration += Date().timeIntervalSince(start)
                displayDuration = accumulatedDuration
            }
            currentSegmentStartDate = nil
            breathScale = 1.0 // Reset animation
        } else {
            // Start / Resume
            isActive = true
            currentSegmentStartDate = Date()
            breathScale = 1.3 // Trigger animation

            timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
                if let start = currentSegmentStartDate {
                    displayDuration = accumulatedDuration + Date().timeIntervalSince(start)
                }
            }
        }
    }

    private func endSession(save: Bool) {
        isActive = false
        timer?.invalidate()
        timer = nil

        if let start = currentSegmentStartDate {
            accumulatedDuration += Date().timeIntervalSince(start)
        }
        displayDuration = accumulatedDuration
        currentSegmentStartDate = nil
        breathScale = 1.0

        if save && accumulatedDuration > 0 {
            let endDate = Date()
            let startDate = endDate.addingTimeInterval(-accumulatedDuration)
            HealthKitManager.shared.saveMindfulSession(startDate: startDate, endDate: endDate) { success, error in
                if let error = error {
                    print("Failed to save mindful session: \(error.localizedDescription)")
                } else if success {
                    print("Mindful session saved successfully.")
                }
            }
        }
    }

    private func timeString(from timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
