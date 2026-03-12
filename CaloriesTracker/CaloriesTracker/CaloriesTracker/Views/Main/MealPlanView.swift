import SwiftUI

struct MealPlanView: View {
    let profile: UserProfileModel
    @State private var vm = MealPlanViewModel()

    var goalLabel: String {
        switch profile.goal {
        case "lose":     return "🏃 Giảm cân"
        case "gain":     return "💪 Tăng cơ"
        default:         return "⚖️ Duy trì"
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    VStack(spacing: 8) {
                        Text(goalLabel)
                            .font(.title2.bold())
                        Text("Mục tiêu: \(Int(profile.targetCalories)) kcal/ngày")
                            .font(.subheadline).foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(20)
                    .background(Color.black)
                    .foregroundColor(.white)
                    .cornerRadius(20)
                    .padding(.horizontal)

                    // Diet picker
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(vm.dietOptions, id: \.0) { option in
                                Button {
                                    vm.selectedDiet = option.0
                                } label: {
                                    Text(option.1)
                                        .font(.subheadline.bold())
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 8)
                                        .background(vm.selectedDiet == option.0 ? Color.black : Color.gray.opacity(0.1))
                                        .foregroundColor(vm.selectedDiet == option.0 ? .white : .primary)
                                        .cornerRadius(20)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }

                    // Generate button
                    Button {
                        vm.generatePlan(profile: profile)
                    } label: {
                        Label("Tạo kế hoạch ăn hôm nay", systemImage: "sparkles")
                            .frame(maxWidth: .infinity)
                            .padding(16)
                            .background(Color.black)
                            .foregroundColor(.white)
                            .cornerRadius(16)
                            .font(.headline)
                    }
                    .padding(.horizontal)

                    // Content
                    switch vm.state {
                    case .idle:
                        idleView

                    case .loading:
                        VStack(spacing: 12) {
                            ProgressView().scaleEffect(1.3)
                            Text("Đang tạo kế hoạch ăn...").font(.subheadline).foregroundStyle(.secondary)
                        }
                        .padding(40)

                    case .success(let plan):
                        mealPlanContent(plan)

                    case .error(let msg):
                        VStack(spacing: 10) {
                            Image(systemName: "exclamationmark.circle")
                                .font(.largeTitle).foregroundStyle(.red)
                            Text(msg).font(.subheadline).foregroundStyle(.secondary)
                        }
                        .padding(40)
                    }
                }
                .padding(.top)
            }
            .background(Color.gray.opacity(0.07))
            .navigationTitle("Kế hoạch ăn")
        }
    }

    var idleView: some View {
        VStack(spacing: 12) {
            Image(systemName: "fork.knife.circle")
                .font(.system(size: 60))
                .foregroundStyle(.black.opacity(0.15))
            Text("Nhấn tạo kế hoạch để nhận\ngợi ý bữa ăn phù hợp với mục tiêu")
                .font(.subheadline).foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(40)
    }

    @ViewBuilder
    func mealPlanContent(_ plan: DayMealPlan) -> some View {
        VStack(spacing: 16) {
            // Nutrition summary
            VStack(spacing: 12) {
                Text("Tổng dinh dưỡng hôm nay").font(.subheadline.bold())
                HStack(spacing: 0) {
                    NutritionStat(label: "Calo",    value: "\(Int(plan.totalCalories))", unit: "kcal", color: .black)
                    NutritionStat(label: "Protein", value: "\(Int(plan.totalProtein))",  unit: "g",    color: .orange)
                    NutritionStat(label: "Carbs",   value: "\(Int(plan.totalCarbs))",    unit: "g",    color: .blue)
                    NutritionStat(label: "Chất béo",value: "\(Int(plan.totalFat))",      unit: "g",    color: .green)
                }
            }
            .padding(16)
            .background(Color.white)
            .cornerRadius(20)
            .padding(.horizontal)

            // Meals
            let mealTimes = ["☀️ Bữa sáng", "🌤️ Bữa trưa", "🌙 Bữa tối"]
            ForEach(Array(plan.meals.enumerated()), id: \.0) { i, meal in
                MealCard(
                    mealTime: mealTimes[safe: i] ?? "🍽️ Bữa ăn",
                    meal: meal
                )
                .padding(.horizontal)
            }
        }
    }
}

// MARK: - Meal Card
struct MealCard: View {
    let mealTime: String
    let meal: MealPlanItem

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(mealTime).font(.caption.bold()).foregroundStyle(.secondary)

            HStack(spacing: 14) {
                AsyncImage(url: URL(string: meal.imageURL)) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    Color.gray.opacity(0.2)
                }
                .frame(width: 72, height: 72)
                .clipShape(RoundedRectangle(cornerRadius: 12))

                VStack(alignment: .leading, spacing: 6) {
                    Text(meal.title)
                        .font(.subheadline.bold())
                        .lineLimit(2)
                    HStack(spacing: 12) {
                        Label("\(meal.readyInMinutes) phút", systemImage: "clock")
                        Label("\(meal.servings) phần", systemImage: "person")
                    }
                    .font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
            }

            if let url = meal.sourceUrl, let link = URL(string: url) {
                Link(destination: link) {
                    Label("Xem công thức", systemImage: "arrow.up.right")
                        .font(.caption.bold())
                        .foregroundColor(.black)
                }
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(20)
    }
}

// MARK: - Nutrition Stat
struct NutritionStat: View {
    let label: String
    let value: String
    let unit: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(value).font(.title3.bold()).foregroundColor(color)
            Text(unit).font(.caption2).foregroundStyle(.secondary)
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Safe Array subscript
extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
