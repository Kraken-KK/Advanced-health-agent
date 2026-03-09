import SwiftUI

struct CalorieTrackerView: View {
    @State private var calories: String = ""
    @State private var mealName: String = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Calorie Tracker")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.top)

                // Input Section
                VStack(spacing: 15) {
                    TextField("Meal Name (e.g., Oatmeal)", text: $mealName)
                        .padding()
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(10)

                    TextField("Calories (kcal)", text: $calories)
                        .padding()
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(10)
                        .keyboardType(.numberPad)

                    Button(action: {
                        guard let cal = Double(calories), !mealName.isEmpty else { return }
                        HealthKitManager.shared.saveDietaryEnergy(calories: cal) { success, _ in
                            if success {
                                HapticsManager.shared.notification(type: .success)
                                mealName = ""
                                calories = ""
                            }
                        }
                    }) {
                        Text("Log Meal")
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green.opacity(0.6))
                            .cornerRadius(10)
                            .foregroundColor(.white)
                    }
                    .opacity((Double(calories) != nil && !mealName.isEmpty) ? 1.0 : 0.6)
                    .disabled(!(Double(calories) != nil && !mealName.isEmpty))
                }
                .padding()
                .glassEffect()

                // Summary Section
                VStack(alignment: .leading) {
                    Text("Today's Summary")
                        .font(.title2)
                        .fontWeight(.bold)

                    HStack {
                        VStack {
                            Text("Consumed")
                                .font(.caption)
                            Text("1200")
                                .font(.title)
                                .fontWeight(.bold)
                        }
                        Spacer()
                        VStack {
                            Text("Remaining")
                                .font(.caption)
                            Text("800")
                                .font(.title)
                                .fontWeight(.bold)
                        }
                    }
                    .padding()
                }
                .padding()
                .glassEffect()

                Spacer()
            }
            .padding()
        }
    }
}
