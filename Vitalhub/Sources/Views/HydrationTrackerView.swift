import SwiftUI

struct Wave: Shape {
    var offset: Angle
    var percent: Double

    var animatableData: Double {
        get { offset.degrees }
        set { offset = Angle(degrees: newValue) }
    }

    func path(in rect: CGRect) -> Path {
        var p = Path()

        let lowfudge = 0.02
        let highfudge = 0.98

        let newpercent = lowfudge + (highfudge - lowfudge) * percent
        let waveHeight = 0.035 * rect.height
        let yOffset = CGFloat(1 - newpercent) * (rect.height - 4 * waveHeight) + 2 * waveHeight
        let startAngle = offset
        let endAngle = offset + Angle(degrees: 360)

        p.move(to: CGPoint(x: 0, y: yOffset + waveHeight * CGFloat(sin(offset.radians))))

        for angle in stride(from: startAngle.degrees, through: endAngle.degrees, by: 5) {
            let x = CGFloat((angle - startAngle.degrees) / 360) * rect.width
            p.addLine(to: CGPoint(x: x, y: yOffset + waveHeight * CGFloat(sin(Angle(degrees: angle).radians))))
        }

        p.addLine(to: CGPoint(x: rect.width, y: rect.height))
        p.addLine(to: CGPoint(x: 0, y: rect.height))
        p.closeSubpath()

        return p
    }
}

struct HydrationTrackerView: View {
    @ObservedObject var healthKitManager = HealthKitManager.shared
    @Environment(\.presentationMode) var presentationMode
    @State private var waveOffset = Angle(degrees: 0)

    let dailyGoal: Double = 2500.0 // 2.5L

    var progress: Double {
        min(healthKitManager.waterIntake / dailyGoal, 1.0)
    }

    var body: some View {
        NavigationView {
            ZStack {
                Theme.background.ignoresSafeArea()

                VStack(spacing: 30) {
                    Text("Daily Hydration")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .padding(.top)

                    // Wave Animation Container
                    ZStack {
                        Circle()
                            .stroke(Color.blue.opacity(0.2), lineWidth: 10)
                            .frame(width: 250, height: 250)

                        ZStack {
                            Wave(offset: Angle(degrees: waveOffset.degrees), percent: progress)
                                .fill(Color.cyan.opacity(0.5))
                                .frame(width: 250, height: 250)
                                .clipShape(Circle())

                            Wave(offset: Angle(degrees: waveOffset.degrees + 90), percent: progress)
                                .fill(Color.blue.opacity(0.8))
                                .frame(width: 250, height: 250)
                                .clipShape(Circle())
                        }
                        .mask(Circle())

                        VStack {
                            Text("\(Int(healthKitManager.waterIntake)) ml")
                                .font(.system(size: 40, weight: .bold, design: .rounded))
                                .foregroundColor(progress > 0.4 ? .white : .primary)

                            Text("Goal: \(Int(dailyGoal)) ml")
                                .font(.headline)
                                .foregroundColor(progress > 0.4 ? .white.opacity(0.8) : .secondary)
                        }
                    }
                    .padding(.vertical, 20)
                    .onAppear {
                        withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
                            waveOffset = Angle(degrees: 360)
                        }
                    }

                    // Quick Add Buttons
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Quick Add")
                            .font(.headline)
                            .padding(.horizontal)

                        HStack(spacing: 15) {
                            WaterAddButton(amount: 250, icon: "drop.fill")
                            WaterAddButton(amount: 500, icon: "drop.fill")
                            WaterAddButton(amount: 1000, icon: "drop.fill")
                        }
                        .padding(.horizontal)
                    }

                    Spacer()
                }
            }
            .navigationBarItems(trailing: Button("Done") {
                presentationMode.wrappedValue.dismiss()
            })
        }
    }
}

struct WaterAddButton: View {
    let amount: Double
    let icon: String

    var body: some View {
        Button(action: {
            HapticsManager.shared.impact(style: .medium)
            HealthKitManager.shared.saveWaterIntake(amountML: amount) { success, _ in
                if success {
                    HapticsManager.shared.notification(type: .success)
                    HealthKitManager.shared.fetchHealthData() // Refresh
                }
            }
        }) {
            VStack {
                Image(systemName: icon)
                    .font(.title)
                    .foregroundColor(.blue)
                    .padding(.bottom, 5)

                Text("+\(Int(amount)) ml")
                    .font(.caption)
                    .fontWeight(.bold)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .glassEffect()
        }
    }
}
