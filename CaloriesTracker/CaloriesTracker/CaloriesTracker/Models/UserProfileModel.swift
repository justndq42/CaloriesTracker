import Foundation
import SwiftData

@Model
class UserProfileModel {
    var name: String
    var gender: String
    var age: Int
    var weight: Double
    var height: Double
    var activityLevel: Int
    var goal: String          
    var isOnboardingDone: Bool
    
    init(
        name: String = "",
        gender: String = "male",
        age: Int = 25,
        weight: Double = 65,
        height: Double = 170,
        activityLevel: Int = 0,
        goal: String = "maintain",
        isOnboardingDone: Bool = false
    ) {
        self.name = name
        self.gender = gender
        self.age = age
        self.weight = weight
        self.height = height
        self.activityLevel = activityLevel
        self.goal = goal
        self.isOnboardingDone = isOnboardingDone
    }
    
    // MARK: - Computed
    var bmr: Double {
        let base = 10 * weight + 6.25 * height - 5 * Double(age)
        return gender == "male" ? base + 5 : base - 161
    }
    
    var activityMultiplier: Double {
        switch activityLevel {
        case 0: return 1.2
        case 1: return 1.375
        case 2: return 1.55
        case 3: return 1.725
        case 4: return 1.9
        default: return 1.2
        }
    }
    
    var tdee: Double { bmr * activityMultiplier }
    
    var targetCalories: Double {
        switch goal {
        case "lose":    return tdee - 500
        case "gain":    return tdee + 300
        default:        return tdee
        }
    }
    
    // MARK: - Helpers
    static let activityLabels = [
        "Ít vận động", "Nhẹ", "Vừa", "Cao", "Rất cao"
    ]
    static let activityDescriptions = [
        "Ngồi văn phòng, ít đi lại",
        "Tập 1–3 ngày/tuần",
        "Tập 3–5 ngày/tuần",
        "Tập 6–7 ngày/tuần",
        "VĐV, lao động nặng"
    ]
    static let activityMultipliers = [1.2, 1.375, 1.55, 1.725, 1.9]
}
