//
//  CreateMealDTO.swift
//  YealthVapor
//
//  Created by Apprenant 87 on 11/12/2026.
//

import Vapor

struct CreateMealIngredientDTO: Content {
    let foodId: UUID
    let quantity: Double
}

struct CreateMealRequestDTO: Content {
    let mealName: String
    let mealType: String?
    let ingredients: [CreateMealIngredientDTO]
}
