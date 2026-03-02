import SwiftUI

struct DashboardView: View {
    @ObservedObject var healthKitManager = HealthKitManager.shared

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                HStack {
                    Text("Today")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    Spacer()
                    Image(systemName: "person.crop.circle.fill")
                        .font(.largeTitle)
                        .foregroundColor(.gray)
                }
                .padding(.horizontal)

                // Activity Summary Card
                VStack(alignment: .leading) {
                    Text("Activity")
                        .font(.headline)
                        .foregroundColor(.secondary)

                    HStack {
                        VStack(alignment: .leading) {
                            HStack {
                                Image(systemName: "flame.fill")
                                    .foregroundColor(.orange)
                                Text("\(Int(healthKitManager.activeEnergy)) kcal")
                                    .font(.title2)
                                    .fontWeight(.bold)
                            }
                            Text("Move")
                                .font(.caption)
                        }
                        Spacer()
                        VStack(alignment: .leading) {
                            HStack {
                                Image(systemName: "figure.walk")
                                    .foregroundColor(.green)
                                Text("\(healthKitManager.stepCount)")
                                    .font(.title2)
                                    .fontWeight(.bold)
                            }
                            Text("Steps")
                                .font(.caption)
                        }
                    }
                    .padding(.top, 5)
                }
                .padding()
                .glassEffect()
                .padding(.horizontal)

                // Heart Rate Card
                VStack(alignment: .leading) {
                    HStack {
                        Image(systemName: "heart.fill")
                            .foregroundColor(.red)
                        Text("Heart Rate")
                            .font(.headline)
                        Spacer()
                        Text("\(Int(healthKitManager.heartRate)) BPM")
                            .font(.title)
                            .fontWeight(.bold)
                    }

                    // Mock Graph
                    HStack(spacing: 4) {
                        ForEach(0..<20) { _ in
                            RoundedRectangle(cornerRadius: 2)
                                .fill(LinearGradient(gradient: Gradient(colors: [Color.red.opacity(0.3), Color.red]), startPoint: .bottom, endPoint: .top))
                                .frame(height: CGFloat.random(in: 20...60))
                        }
                    }
                    .frame(height: 70)
                    .padding(.top)
                }
                .padding()
                .glassEffect()
                .padding(.horizontal)

                // Quick Actions
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 15) {
                        QuickActionCard(title: "Log Water", icon: "drop.fill", color: .blue) {
                            HapticsManager.shared.impact(style: .light)
                        }
                        QuickActionCard(title: "Log Meal", icon: "fork.knife", color: .green) {
                            HapticsManager.shared.impact(style: .light)
                        }
                        QuickActionCard(title: "Meditate", icon: "brain.head.profile", color: .purple) {
                            HapticsManager.shared.impact(style: .light)
                        }
                    }
                    .padding(.horizontal)
                }

                // AI Insights Preview
                VStack(alignment: .leading) {
                    HStack {
                        Image(systemName: "sparkles")
                            .foregroundColor(.yellow)
                        Text("Cobby Insights")
                            .font(.headline)
                    }
                    .padding(.bottom, 5)

                    Text("You're 200 steps away from your daily goal! A quick 5-minute walk will get you there.")
                        .font(.subheadline)
                        .foregroundColor(.primary.opacity(0.8))
                }
                .padding()
                .glassEffect(opacity: 0.4)
                .padding(.horizontal)

                Spacer(minLength: 100) // Space for floating button
            }
            .padding(.top)
        }
        .background(Theme.background)
    }
}

struct QuickActionCard: View {
    let title: String
    let icon: String
    let color: Color
    var action: () -> Void = {}

    var body: some View {
        Button(action: {
            action()
        }) {
            VStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                    .padding(10)
                    .background(color.opacity(0.2))
                    .clipShape(Circle())

                Text(title)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .padding()
            .background(Color.white.opacity(0.1))
            .cornerRadius(15)
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
            )
        }
        .buttonStyle(BouncyCardButtonStyle())
        .accessibilityLabel(title)
    }
}

struct BouncyCardButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .opacity(configuration.isPressed ? 0.8 : 1.0)
            .animation(.interactiveSpring(response: 0.2, dampingFraction: 0.6, blendDuration: 0.2), value: configuration.isPressed)
    }
}
