//
//  MealModels.swift
//  Yealth
//
//  Created by Apprenant 87 on 28/11/2026.
//

import Foundation

struct FoodItem: Identifiable, Codable {
    let id: UUID
    let foodName: String
    let caloriesPer100g: Double
    let proteinsPer100g: Double
    let carbsPer100g: Double
    let fatsPer100g: Double
}

struct MealFoodEntry: Identifiable, Codable {
    let id: UUID
    let food: FoodItem
    let quantity: Double 
    
    var totalCalories: Int {
        Int((food.caloriesPer100g * quantity) / 100.0)
    }
    
    var totalCarbs: Int {
        Int((food.carbsPer100g * quantity) / 100.0)
    }
    
    var totalFats: Int {
        Int((food.fatsPer100g * quantity) / 100.0)
    }
    
    var totalProteins: Int {
        Int((food.proteinsPer100g * quantity) / 100.0)
    }
}
