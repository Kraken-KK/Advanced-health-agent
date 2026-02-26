import Foundation

struct UserProfile: Codable {
    var name: String
    var age: Int
    var height: Double // in cm
    var weight: Double // in kg
    var gender: String
    var activityLevel: String // "Sedentary", "Light", "Moderate", "Active"
}

struct HealthReport: Identifiable, Codable {
    var id: UUID = UUID()
    var date: Date
    var summary: String
    var score: Int // 0-100
    var insights: [String]
}

struct Goal: Identifiable, Codable {
    var id: UUID = UUID()
    var title: String
    var targetValue: Double
    var currentValue: Double
    var unit: String
    var deadline: Date?
    var isCompleted: Bool = false
}

struct DietEntry: Identifiable, Codable {
    var id: UUID = UUID()
    var date: Date
    var mealName: String
    var calories: Double
    var protein: Double
    var carbs: Double
    var fats: Double
}

struct VitalLog: Identifiable, Codable {
    var id: UUID = UUID()
    var date: Date
    var type: String // e.g., "Blood Pressure", "Glucose"
    var value: String
    var unit: String
}

struct ChatMessage: Identifiable, Codable {
    var id: UUID = UUID()
    var content: String
    var isUser: Bool
    var timestamp: Date
}
