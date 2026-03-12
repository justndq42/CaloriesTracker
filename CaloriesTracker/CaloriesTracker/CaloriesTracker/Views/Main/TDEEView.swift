import SwiftUI
import SwiftData

struct TDEEView: View {
    @Bindable var profile: UserProfileModel
    @Environment(\.modelContext) private var context
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    genderSection
                    slidersSection
                    activitySection
                    goalSection
                    resultSection
                }
                .padding()
            }
            .navigationTitle("Tính TDEE")
            .background(Color.gray.opacity(0.07))
            .onChange(of: profile.gender)        { try? context.save() }
            .onChange(of: profile.age)           { try? context.save() }
            .onChange(of: profile.weight)        { try? context.save() }
            .onChange(of: profile.height)        { try? context.save() }
            .onChange(of: profile.activityLevel) { try? context.save() }
            .onChange(of: profile.goal)          { try? context.save() }
        }
    }
    
    var genderSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Giới tính", systemImage: "person").font(.subheadline.bold())
            HStack(spacing: 10) {
                Button { profile.gender = "male" } label: {
                    Text("👨 Nam").frame(maxWidth: .infinity).padding(12)
                        .background(profile.gender == "male" ? Color.black : Color.gray.opacity(0.1))
                        .foregroundColor(profile.gender == "male" ? .white : .primary)
                        .cornerRadius(14).font(.subheadline.bold())
                }
                Button { profile.gender = "female" } label: {
                    Text("👩 Nữ").frame(maxWidth: .infinity).padding(12)
                        .background(profile.gender == "female" ? Color.black : Color.gray.opacity(0.1))
                        .foregroundColor(profile.gender == "female" ? .white : .primary)
                        .cornerRadius(14).font(.subheadline.bold())
                }
            }
        }
        .padding().background(Color.white).cornerRadius(20)
    }
    
    var slidersSection: some View {
        VStack(spacing: 16) {
            VStack(spacing: 8) {
                HStack {
                    Text("Tuổi").font(.subheadline.bold())
                    Spacer()
                    Text("\(profile.age) tuổi").font(.subheadline).foregroundStyle(.secondary)
                }
                Slider(value: Binding(get: { Double(profile.age) }, set: { profile.age = Int($0) }),
                       in: 10...80).tint(.black)
            }
            Divider()
            VStack(spacing: 8) {
                HStack {
                    Text("Cân nặng").font(.subheadline.bold())
                    Spacer()
                    Text(String(format: "%.1f kg", profile.weight)).font(.subheadline).foregroundStyle(.secondary)
                }
                Slider(value: $profile.weight, in: 30...200).tint(.black)
            }
            Divider()
            VStack(spacing: 8) {
                HStack {
                    Text("Chiều cao").font(.subheadline.bold())
                    Spacer()
                    Text(String(format: "%.0f cm", profile.height)).font(.subheadline).foregroundStyle(.secondary)
                }
                Slider(value: $profile.height, in: 100...220).tint(.black)
            }
        }
        .padding().background(Color.white).cornerRadius(20)
    }
    
    var activitySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Mức độ vận động", systemImage: "figure.run").font(.subheadline.bold())
            ForEach(0..<UserProfileModel.activityLabels.count, id: \.self) { i in
                Button { profile.activityLevel = i } label: {
                    HStack {
                        VStack(alignment: .leading) {
                            Text(UserProfileModel.activityLabels[i]).font(.subheadline.bold())
                            Text(UserProfileModel.activityDescriptions[i]).font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        if profile.activityLevel == i {
                            Image(systemName: "checkmark.circle.fill").foregroundColor(.black)
                        }
                    }
                    .padding(12)
                    .background(profile.activityLevel == i ? Color.gray.opacity(0.1) : Color.clear)
                    .overlay(RoundedRectangle(cornerRadius: 14)
                        .stroke(profile.activityLevel == i ? Color.black : Color.gray.opacity(0.2), lineWidth: 1.5))
                    .cornerRadius(14).foregroundColor(.primary)
                }
            }
        }
        .padding().background(Color.white).cornerRadius(20)
    }
    
    var goalSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Mục tiêu", systemImage: "target").font(.subheadline.bold())
            HStack(spacing: 8) {
                ForEach([("lose","🏃 Giảm"),("maintain","⚖️ Duy trì"),("gain","💪 Tăng")], id: \.0) { g in
                    Button { profile.goal = g.0 } label: {
                        Text(g.1).frame(maxWidth: .infinity).padding(12)
                            .background(profile.goal == g.0 ? Color.black : Color.gray.opacity(0.1))
                            .foregroundColor(profile.goal == g.0 ? .white : .primary)
                            .cornerRadius(14).font(.caption.bold())
                    }
                }
            }
        }
        .padding().background(Color.white).cornerRadius(20)
    }
    
    var resultSection: some View {
        VStack(spacing: 12) {
            HStack {
                Text("BMR").font(.subheadline).foregroundStyle(.secondary)
                Spacer()
                Text("\(Int(profile.bmr)) kcal").font(.subheadline.bold())
            }
            Divider()
            HStack {
                Text("TDEE").font(.subheadline).foregroundStyle(.secondary)
                Spacer()
                Text("\(Int(profile.tdee)) kcal").font(.subheadline.bold())
            }
            Divider()
            HStack {
                Text("Mục tiêu hàng ngày").font(.subheadline)
                Spacer()
                Text("\(Int(profile.targetCalories)) kcal").font(.title3.bold())
            }
        }
        .padding().background(Color.gray.opacity(0.08)).cornerRadius(20)
    }
}
