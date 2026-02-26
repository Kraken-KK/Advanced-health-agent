import SwiftUI

struct GoalsView: View {
    @State private var goals: [Goal] = [
        Goal(title: "Walk 10,000 steps", targetValue: 10000, currentValue: 6500, unit: "steps"),
        Goal(title: "Drink 2L Water", targetValue: 2000, currentValue: 1200, unit: "ml"),
        Goal(title: "Sleep 8 Hours", targetValue: 8, currentValue: 6.5, unit: "hours")
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading) {
                Text("Your Goals")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding()

                ForEach($goals) { $goal in
                    GoalRow(goal: goal)
                        .padding(.horizontal)
                        .padding(.vertical, 5)
                }

                Button(action: {
                    // Add new goal action
                }) {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text("Add New Goal")
                    }
                    .font(.headline)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue.opacity(0.2))
                    .cornerRadius(10)
                    .padding()
                }
            }
        }
    }
}

struct GoalRow: View {
    var goal: Goal

    var progress: Double {
        return min(goal.currentValue / goal.targetValue, 1.0)
    }

    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Text(goal.title)
                    .font(.headline)
                Spacer()
                Text("\(Int(goal.currentValue)) / \(Int(goal.targetValue)) \(goal.unit)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .frame(width: geometry.size.width, height: 8)
                        .opacity(0.3)
                        .foregroundColor(.gray)

                    Rectangle()
                        .frame(width: min(CGFloat(progress) * geometry.size.width, geometry.size.width), height: 8)
                        .foregroundColor(progress >= 1.0 ? .green : .blue)
                        .animation(.linear, value: progress)
                }
                .cornerRadius(4)
            }
            .frame(height: 8)
        }
        .padding()
        .glassEffect()
    }
}
