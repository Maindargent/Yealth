//
//  FoodController.swift
//  YealthVapor
//
//  Created by Apprenant 87 on 11/12/2026.
//
import Fluent
import Vapor

struct CreateFoodRequestDTO: Content {
    let foodName: String
    let caloriesPer100g: Double
    let proteinsPer100g: Double
    let carbsPer100g: Double
    let fatsPer100g: Double
    let availableQuantity: Double
    let offBarcode: String?
}

struct FoodController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let foods = routes.grouped("foods")
        foods.get(use: getUserFoods)
        foods.post(use: addOrUpdateFoodStock)
    }

    @Sendable
    func getUserFoods(req: Request) async throws -> [Food] {
        let user = try req.auth.require(User.self)
        let userID = try user.requireID()

        return try await Food.query(on: req.db)
            .filter(\.$user.$id == userID)
            .filter(\.$availableQuantity > 0)
            .all()
    }

    @Sendable
    func addOrUpdateFoodStock(req: Request) async throws -> Food {
        let user = try req.auth.require(User.self)
        let userID = try user.requireID()
        let dto = try req.content.decode(CreateFoodRequestDTO.self)

        if let existing = try await Food.query(on: req.db)
            .filter(\.$user.$id == userID)
            .filter(\.$foodName == dto.foodName)
            .first() {
            existing.availableQuantity += dto.availableQuantity
            try await existing.update(on: req.db)
            return existing
        }

        let food = Food(
            foodName: dto.foodName,
            caloriesPer100g: dto.caloriesPer100g,
            proteinsPer100g: dto.proteinsPer100g,
            carbsPer100g: dto.carbsPer100g,
            fatsPer100g: dto.fatsPer100g,
            availableQuantity: dto.availableQuantity,
            offBarcode: dto.offBarcode,
            userID: userID
        )
        try await food.save(on: req.db)
        return food
    }
}
