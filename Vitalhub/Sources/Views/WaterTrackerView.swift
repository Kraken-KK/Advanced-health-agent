import SwiftUI

struct WaterTrackerView: View {
    @ObservedObject var healthKitManager = HealthKitManager.shared
    @Environment(\.presentationMode) var presentationMode

    // Daily goal in liters (e.g., 2.5L)
    let dailyGoal: Double = 2.5

    @State private var customAmount: String = ""
    @State private var isAnimating = false

    var progress: Double {
        min(healthKitManager.waterConsumed / dailyGoal, 1.0)
    }

    var body: some View {
        NavigationView {
            ZStack {
                Theme.background.edgesIgnoringSafeArea(.all)

                ScrollView {
                    VStack(spacing: 30) {
                        // Circular Progress Indicator
                        ZStack {
                            // Background Circle
                            Circle()
                                .stroke(Color.blue.opacity(0.2), lineWidth: 20)

                            // Progress Circle
                            Circle()
                                .trim(from: 0.0, to: isAnimating ? CGFloat(progress) : 0.0)
                                .stroke(
                                    LinearGradient(gradient: Gradient(colors: [.cyan, .blue]), startPoint: .topLeading, endPoint: .bottomTrailing),
                                    style: StrokeStyle(lineWidth: 20, lineCap: .round)
                                )
                                .rotationEffect(.degrees(-90))
                                .animation(.easeOut(duration: 1.0), value: isAnimating)
                                .animation(.easeOut(duration: 1.0), value: progress)

                            // Inner Content
                            VStack {
                                Image(systemName: "drop.fill")
                                    .font(.system(size: 40))
                                    .foregroundColor(.blue)
                                    .padding(.bottom, 5)
                                    .symbolEffect(.bounce, value: healthKitManager.waterConsumed)

                                Text(String(format: "%.1f L", healthKitManager.waterConsumed))
                                    .font(.system(size: 40, weight: .bold, design: .rounded))

                                Text("of \(String(format: "%.1f", dailyGoal)) L goal")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .frame(width: 250, height: 250)
                        .padding(.top, 40)

                        // Quick Add Buttons
                        VStack(alignment: .leading, spacing: 15) {
                            Text("Quick Add")
                                .font(.headline)
                                .padding(.horizontal)

                            HStack(spacing: 15) {
                                WaterQuickAddButton(amount: 0.25, label: "250 ml", icon: "cup.and.saucer.fill") { addWater(0.25) }
                                WaterQuickAddButton(amount: 0.5, label: "500 ml", icon: "mug.fill") { addWater(0.5) }
                                WaterQuickAddButton(amount: 1.0, label: "1 L", icon: "bottle.fill") { addWater(1.0) }
                            }
                            .padding(.horizontal)
                        }

                        // Custom Amount
                        VStack(alignment: .leading, spacing: 15) {
                            Text("Custom Amount")
                                .font(.headline)

                            HStack {
                                TextField("Amount in liters (e.g., 0.3)", text: $customAmount)
                                    .keyboardType(.decimalPad)
                                    .padding()
                                    .background(Color.white.opacity(0.1))
                                    .cornerRadius(10)
                                    .submitLabel(.done)

                                Button(action: {
                                    if let amount = Double(customAmount) {
                                        addWater(amount)
                                        customAmount = ""
                                    }
                                }) {
                                    Image(systemName: "plus")
                                        .font(.title2)
                                        .foregroundColor(.white)
                                        .padding()
                                        .background(Theme.glassGradient)
                                        .clipShape(Circle())
                                }
                                .disabled(customAmount.isEmpty || Double(customAmount) == nil)
                                .opacity((customAmount.isEmpty || Double(customAmount) == nil) ? 0.5 : 1.0)
                            }
                        }
                        .padding()
                        .glassEffect()
                        .padding(.horizontal)

                        Spacer()
                    }
                }
            }
            .navigationTitle("Hydration")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
            .onAppear {
                // Trigger animation after view appears
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    isAnimating = true
                }
            }
        }
    }

    private func addWater(_ liters: Double) {
        healthKitManager.saveWater(liters: liters) { success, _ in
            if success {
                HapticsManager.shared.notification(type: .success)
            } else {
                HapticsManager.shared.notification(type: .error)
            }
        }
    }
}

struct WaterQuickAddButton: View {
    let amount: Double
    let label: String
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(.blue)
                    .padding()
                    .background(Color.blue.opacity(0.2))
                    .clipShape(Circle())

                Text(label)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical)
            .background(Theme.glassGradient)
            .cornerRadius(15)
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
            )
        }
    }
}
