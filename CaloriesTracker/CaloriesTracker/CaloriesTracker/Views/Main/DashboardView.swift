import SwiftUI
import SwiftData

struct DashboardView: View {
    let profile: UserProfileModel
    @Environment(AppViewModel.self) private var vm
    @Query private var allEntries: [DiaryEntryModel]
    
    var todayEntries: [DiaryEntryModel] {
        allEntries.filter { Calendar.current.isDateInToday($0.date) }
    }
    var totalCal: Int    { todayEntries.reduce(0) { $0 + $1.calories } }
    var totalProtein: Double { todayEntries.reduce(0) { $0 + $1.protein } }
    var totalCarbs: Double   { todayEntries.reduce(0) { $0 + $1.carbs } }
    var totalFat: Double     { todayEntries.reduce(0) { $0 + $1.fat } }
    var progress: Double { min(Double(totalCal) / profile.targetCalories, 1.0) }
    var remaining: Int   { Int(profile.targetCalories) - totalCal }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Greeting
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(Date().formatted(.dateTime.weekday(.wide).day().month()))
                                .font(.subheadline).foregroundStyle(.secondary)
                            Text("Xin chào, \(profile.name) 👋").font(.title.bold())
                        }
                        Spacer()
                        Circle().fill(Color.gray.opacity(0.15))
                            .frame(width: 44, height: 44)
                            .overlay(Text("🧑").font(.title3))
                    }
                    .padding(.horizontal)
                    
                    // Ring Card
                    VStack(spacing: 20) {
                        HStack(spacing: 24) {
                            ZStack {
                                Circle().stroke(Color.white.opacity(0.15), lineWidth: 10)
                                    .frame(width: 110, height: 110)
                                Circle().trim(from: 0, to: progress)
                                    .stroke(Color.white, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                                    .frame(width: 110, height: 110)
                                    .rotationEffect(.degrees(-90))
                                    .animation(.easeInOut(duration: 0.8), value: progress)
                                VStack(spacing: 2) {
                                    Text("\(totalCal)").font(.title2.bold()).foregroundColor(.white)
                                    Text("kcal").font(.caption).foregroundColor(.white.opacity(0.6))
                                }
                            }
                            VStack(alignment: .leading, spacing: 12) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Mục tiêu").font(.caption).foregroundColor(.white.opacity(0.6))
                                    Text("\(Int(profile.targetCalories)) kcal")
                                        .font(.title3.bold()).foregroundColor(.white)
                                }
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.white.opacity(0.1)).frame(height: 52)
                                    .overlay(VStack(spacing: 2) {
                                        Text("Còn lại").font(.caption).foregroundColor(.white.opacity(0.6))
                                        Text("\(remaining >= 0 ? "+" : "")\(remaining) kcal")
                                            .font(.headline.bold())
                                            .foregroundColor(remaining >= 0 ? .green : .red)
                                    })
                            }
                        }
                        HStack(spacing: 8) {
                            MacroBadge(label: "Protein",  value: "\(Int(totalProtein))g", color: .orange)
                            MacroBadge(label: "Carbs",    value: "\(Int(totalCarbs))g",   color: .blue)
                            MacroBadge(label: "Chất béo", value: "\(Int(totalFat))g",     color: .green)
                        }
                    }
                    .padding(24)
                    .background(RoundedRectangle(cornerRadius: 24).fill(Color.black.gradient))
                    .padding(.horizontal)
                    
                    // Today meals
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Hôm nay").font(.headline.bold()).padding(.horizontal)
                        if todayEntries.isEmpty {
                            Text("Chưa có bữa ăn nào").font(.subheadline)
                                .foregroundStyle(.secondary).padding()
                        } else {
                            ForEach(todayEntries.prefix(4)) { entry in
                                HStack {
                                    Circle().fill(colorFor(entry.meal)).frame(width: 8, height: 8)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(entry.foodName).font(.subheadline.bold())
                                        Text(entry.meal).font(.caption).foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Text("\(entry.calories) kcal").font(.subheadline.bold())
                                }
                                .padding(.horizontal)
                                Divider().padding(.leading)
                            }
                        }
                    }
                    .padding(.vertical, 12)
                    .background(Color.white).cornerRadius(20).padding(.horizontal)
                }
                .padding(.top)
            }
            .background(Color.gray.opacity(0.07))
            .navigationBarHidden(true)
        }
    }
    
    func colorFor(_ meal: String) -> Color {
        switch meal {
        case "Sáng":  return .orange
        case "Trưa":  return .green
        case "Snack": return .purple
        case "Tối":   return .blue
        default:      return .gray
        }
    }
}
