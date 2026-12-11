//
//  MealViewModel.swift
//  Yealth
//
//  Created by Apprenant 87 on 28/11/2026.
//

import Foundation
import Observation

enum MealTabSelection: String, CaseIterable {
    case myFood = "My food"
    case myMeal = "My meal"
}

@MainActor
@Observable
class MealViewModel {
    var selectedTab: MealTabSelection = .myMeal
    var meals: [Meal] = []
    var savedFoods: [FoodItem] = []
    var searchResults: [FoodItem] = []
    var isSearching = false
    var errorMessage: String?
    
    var availableFoods: [FoodItem] {
        savedFoods.filter { $0.availableQuantity > 0 }
    }
    
    var totalAllMealsCalories: Int {
        meals.reduce(0) { $0 + $1.totalCalories }
    }
    
    var totalAllMealsWeight: Int {
        meals.reduce(0) { $0 + $1.totalWeight }
    }
    
    var totalFoodItemsCount: Int {
        meals.reduce(0) { $0 + $1.entries.count }
    }
    
    func searchFood(query: String, vegetarianOnly: Bool = false) async {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count >= 2 else {
            searchResults = []
            return
        }
        
        isSearching = true
        errorMessage = nil
        
        do {
            searchResults = try await APIService.shared.searchFoodsOpenFoodFacts(
                query: trimmed,
                vegetarianOnly: vegetarianOnly
            )
        } catch {
            print("ERREUR EXACTE : \(String(reflecting: error))")
            errorMessage = "Détail : \(error.localizedDescription)"
        }
        isSearching = false
    }
    
    func addStockToCatalog(_ food: FoodItem, quantity: Double) {
        if let index = savedFoods.firstIndex(where: { $0.foodName.lowercased() == food.foodName.lowercased() }) {
            savedFoods[index].availableQuantity += quantity
        } else {
            var newFood = food
            newFood.availableQuantity = quantity
            savedFoods.append(newFood)
        }
    }
    
    func createMeal(mealName: String, entries: [MealFoodEntry], token: String) async {
        let newMeal = Meal(id: UUID(), mealName: mealName, entries: entries)
        meals.insert(newMeal, at: 0)
        
        for entry in entries {
            if let index = savedFoods.firstIndex(where: { $0.id == entry.food.id }) {
                let remaining = max(0, savedFoods[index].availableQuantity - entry.quantity)
                savedFoods[index].availableQuantity = remaining
            }
            
            do {
                try await APIService.shared.saveMealEntryToVapor(
                    food: entry.food,
                    quantity: entry.quantity,
                    token: token
                )
            } catch {
                print("Erreur sauvegarde Vapor : \(error)")
                errorMessage = "Repas enregistré localement, mais échec de synchronisation serveur."
            }
        }
    }
}
