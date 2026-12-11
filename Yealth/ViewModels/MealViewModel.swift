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
    
        func loadInitialData() async {
            do {
                async let fetchedFoods = APIService.shared.fetchAvailableFoods()
                async let fetchedMeals = APIService.shared.fetchMeals()
                self.savedFoods = try await fetchedFoods
                self.meals = try await fetchedMeals
            } catch {
                print("Erreur chargement Vapor : \(error)")
                errorMessage = "Impossible de charger les données depuis le serveur."
            }
        }
        
        func addStockToCatalog(_ food: FoodItem, quantity: Double) async {
            do {
                let savedFood = try await APIService.shared.saveFoodToVapor(food, quantity: quantity)
                if let index = savedFoods.firstIndex(where: { $0.id == savedFood.id }) {
                    savedFoods[index] = savedFood
                } else {
                    savedFoods.append(savedFood)
                }
            } catch {
                print("Erreur ajout stock Vapor : \(error)")
                errorMessage = "Erreur lors de l'enregistrement de l'aliment en stock."
            }
        }
        
        func createMeal(mealName: String, entries: [MealFoodEntry]) async {
            do {
                try await APIService.shared.createMealOnVapor(mealName: mealName, entries: entries)
                await loadInitialData()
            } catch {
                print("Erreur création repas Vapor : \(error)")
                errorMessage = "Erreur lors de la création du repas."
            }
        }
}
