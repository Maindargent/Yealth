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
    var mealEntries: [MealFoodEntry] = []
    var savedFoods: [FoodItem] = []    
    var searchResults: [FoodItem] = []
    var isSearching = false
    var errorMessage: String?
    
    init() {
        loadMockData()
    }
    
    var totalMealCalories: Int {
        mealEntries.reduce(0) { $0 + $1.totalCalories }
    }
    
    var totalMealWeight: Int {
        Int(mealEntries.reduce(0) { $0 + $1.quantity })
    }
    
    func loadMockData() {
        let rice = FoodItem(id: UUID(), foodName: "Rice", caloriesPer100g: 60, proteinsPer100g: 6, carbsPer100g: 5, fatsPer100g: 4.5)
        let chicken = FoodItem(id: UUID(), foodName: "Chicken", caloriesPer100g: 60, proteinsPer100g: 6, carbsPer100g: 5, fatsPer100g: 4.5)
        let broccoli = FoodItem(id: UUID(), foodName: "broccoli", caloriesPer100g: 60, proteinsPer100g: 6, carbsPer100g: 5, fatsPer100g: 4.5)
        
        self.savedFoods = [rice, chicken, broccoli]
        self.mealEntries = [
            MealFoodEntry(id: UUID(), food: rice, quantity: 200),
            MealFoodEntry(id: UUID(), food: chicken, quantity: 200),
            MealFoodEntry(id: UUID(), food: broccoli, quantity: 200)
        ]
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
            print("🚨 ERREUR EXACTE : \(String(reflecting: error))")
            errorMessage = "Détail : \(error.localizedDescription)"
        }
        
        isSearching = false
    }
    
    func saveFoodToCatalog(_ food: FoodItem) {
        if !savedFoods.contains(where: { $0.foodName.lowercased() == food.foodName.lowercased() }) {
            savedFoods.append(food)
        }
    }
    
    func addFoodToMeal(_ food: FoodItem, quantity: Double, token: String) async {
        let newEntry = MealFoodEntry(id: UUID(), food: food, quantity: quantity)
        mealEntries.append(newEntry)
        
        if !savedFoods.contains(where: { $0.foodName.lowercased() == food.foodName.lowercased() }) {
            savedFoods.append(food)
        }
        
        do {
            try await APIService.shared.saveMealEntryToVapor(food: food, quantity: quantity, token: token)
        } catch {
            print("Erreur sauvegarde Vapor : \(error)")
            errorMessage = "Aliment ajouté localement, mais échec de la synchronisation serveur."
        }
    }
}
