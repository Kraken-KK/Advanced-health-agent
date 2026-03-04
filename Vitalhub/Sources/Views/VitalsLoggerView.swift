import SwiftUI

struct VitalsLoggerView: View {
    @State private var systolic = ""
    @State private var diastolic = ""
    @State private var bloodSugar = ""
    @State private var temperature = ""

    @State private var alertMessage = ""
    @State private var showAlert = false

    var isValid: Bool {
        return (Double(systolic) != nil && Double(diastolic) != nil) ||
               Double(bloodSugar) != nil ||
               Double(temperature) != nil
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Log Vitals")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.top)

                // Blood Pressure Section
                VStack(alignment: .leading) {
                    Text("Blood Pressure")
                        .font(.headline)
                    HStack {
                        TextField("Systolic", text: $systolic)
                            .padding()
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(10)
                            .keyboardType(.numberPad)

                        Text("/")
                            .font(.title)

                        TextField("Diastolic", text: $diastolic)
                            .padding()
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(10)
                            .keyboardType(.numberPad)
                    }
                }
                .padding()
                .glassEffect()

                // Blood Sugar Section
                VStack(alignment: .leading) {
                    Text("Blood Glucose (mg/dL)")
                        .font(.headline)
                    TextField("Value", text: $bloodSugar)
                        .padding()
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(10)
                        .keyboardType(.decimalPad)
                }
                .padding()
                .glassEffect()

                // Temperature Section
                VStack(alignment: .leading) {
                    Text("Body Temperature (°C)")
                        .font(.headline)
                    TextField("Value", text: $temperature)
                        .padding()
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(10)
                        .keyboardType(.decimalPad)
                }
                .padding()
                .glassEffect()

                Button("Save Logs") {
                    saveVitals()
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Theme.glassGradient)
                .cornerRadius(10)
                .padding(.top)
                .disabled(!isValid)
                .opacity(isValid ? 1.0 : 0.6)

                Spacer()
            }
            .padding()
        }
        .alert(isPresented: $showAlert) {
            Alert(title: Text("Log Vitals"), message: Text(alertMessage), dismissButton: .default(Text("OK")))
        }
    }

    func saveVitals() {
        var savedCount = 0
        let group = DispatchGroup()

        // Save Blood Pressure
        if let sys = Double(systolic), let dia = Double(diastolic) {
            group.enter()
            HealthKitManager.shared.saveBloodPressure(systolic: sys, diastolic: dia) { success, _ in
                if success { savedCount += 1 }
                group.leave()
            }
        }

        // Save Blood Glucose
        if let glu = Double(bloodSugar) {
            group.enter()
            HealthKitManager.shared.saveBloodGlucose(value: glu) { success, _ in
                if success { savedCount += 1 }
                group.leave()
            }
        }

        // Save Temperature
        if let temp = Double(temperature) {
            group.enter()
            HealthKitManager.shared.saveBodyTemperature(value: temp) { success, _ in
                if success { savedCount += 1 }
                group.leave()
            }
        }

        group.notify(queue: .main) {
            if savedCount > 0 {
                HapticsManager.shared.notification(type: .success)
                alertMessage = "Successfully saved \(savedCount) vital(s) to HealthKit."
                // Clear fields
                systolic = ""
                diastolic = ""
                bloodSugar = ""
                temperature = ""
            } else {
                HapticsManager.shared.notification(type: .error)
                alertMessage = "No valid data entered or permission denied."
            }
            showAlert = true
        }
    }
}
