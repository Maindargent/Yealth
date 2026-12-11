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
    var availableQuantity: Double = 0
    
    enum CodingKeys: String, CodingKey {
        case id, foodName, caloriesPer100g, proteinsPer100g, carbsPer100g, fatsPer100g, availableQuantity
    }
    
    init(
        id: UUID = UUID(),
        foodName: String,
        caloriesPer100g: Double,
        proteinsPer100g: Double,
        carbsPer100g: Double,
        fatsPer100g: Double,
        availableQuantity: Double = 0
    ) {
        self.id = id
        self.foodName = foodName
        self.caloriesPer100g = caloriesPer100g
        self.proteinsPer100g = proteinsPer100g
        self.carbsPer100g = carbsPer100g
        self.fatsPer100g = fatsPer100g
        self.availableQuantity = availableQuantity
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        self.foodName = try container.decode(String.self, forKey: .foodName)
        self.caloriesPer100g = try container.decode(Double.self, forKey: .caloriesPer100g)
        self.proteinsPer100g = try container.decode(Double.self, forKey: .proteinsPer100g)
        self.carbsPer100g = try container.decode(Double.self, forKey: .carbsPer100g)
        self.fatsPer100g = try container.decode(Double.self, forKey: .fatsPer100g)
        self.availableQuantity = try container.decodeIfPresent(Double.self, forKey: .availableQuantity) ?? 0
    }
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

struct Meal: Identifiable, Codable {
    let id: UUID
    var mealName: String
    var date: Date = Date()
    var entries: [MealFoodEntry]
    
    var totalCalories: Int {
        entries.reduce(0) { $0 + $1.totalCalories }
    }
    
    var totalWeight: Int {
        Int(entries.reduce(0) { $0 + $1.quantity })
    }
}
