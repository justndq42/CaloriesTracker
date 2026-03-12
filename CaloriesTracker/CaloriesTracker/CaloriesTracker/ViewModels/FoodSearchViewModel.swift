import Foundation
import SwiftData

enum SearchState {
    case idle([FoodItem])
    case loading
    case success([FoodItem])
    case error(String)
}

@Observable
class FoodSearchViewModel {
    var searchQuery: String = ""
    var searchState: SearchState = .idle([])
    private var searchTask: Task<Void, Never>?

    func loadRecommended() {
        searchState = .idle([])
        Task { @MainActor in
            do {
                let items = try await FoodAPIService.shared.loadRecommended()
                searchState = .idle(items)
                print("Recommended loaded: \(items.count)")
            } catch {
                print("Recommended error: \(error)")
                searchState = .idle([])
            }
        }
    }

    func onSearchQueryChanged() {
        searchTask?.cancel()
        searchTask = nil

        let trimmed = searchQuery.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else {
            loadRecommended()
            return
        }

        searchState = .loading

        searchTask = Task {
            try? await Task.sleep(nanoseconds: 700_000_000) // debounce 0.7s
            guard !Task.isCancelled else { return }
            await performSearch(query: trimmed)
        }
    }

    @MainActor
    private func performSearch(query: String) async {
        guard !Task.isCancelled else { return }
        searchState = .loading
        do {
            let results = try await FoodAPIService.shared.searchFood(query: query)
            guard !Task.isCancelled else { return }
            searchState = results.isEmpty
                ? .error("Không tìm thấy '\(query)'")
                : .success(results)
        } catch {
            guard !Task.isCancelled else { return }
            print("Search error: \(error)")
            searchState = .error("Lỗi kết nối. Kiểm tra internet và thử lại.")
        }
    }

    func addEntry(food: FoodItem, meal: String, context: ModelContext) {
        let entry = DiaryEntryModel(
            foodName: food.name,
            calories: food.calories,
            protein:  food.protein,
            carbs:    food.carbs,
            fat:      food.fat,
            unit:     food.unit,
            meal:     meal
        )
        context.insert(entry)
        try? context.save()
    }
    @MainActor
    func searchOnline() async {
        let trimmed = searchQuery.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        await performSearch(query: trimmed)
    }
}
