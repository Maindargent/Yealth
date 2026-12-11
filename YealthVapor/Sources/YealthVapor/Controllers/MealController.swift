//
//  MealController.swift
//  YealthVapor
//
//  Created by Apprenant 87 on 11/12/2026.
//

import Fluent
import Vapor

struct MealController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let meals = routes.grouped("meals")
        meals.get(use: getUserMeals)
        meals.post(use: createMeal)
    }

    @Sendable
    func getUserMeals(req: Request) async throws -> [Meal] {
        let user = try req.auth.require(User.self)
        let userID = try user.requireID()

        return try await Meal.query(on: req.db)
            .filter(\.$user.$id == userID)
            .with(\.$entries) { entry in
                entry.with(\.$food)
            }
            .sort(\.$mealDate, .descending)
            .all()
    }

    @Sendable
    func createMeal(req: Request) async throws -> HTTPStatus {
        let user = try req.auth.require(User.self)
        let userID = try user.requireID()
        let dto = try req.content.decode(CreateMealRequestDTO.self)

        guard !dto.ingredients.isEmpty else {
            throw Abort(.badRequest, reason: "Un repas doit contenir au moins un ingrédient.")
        }

        try await req.db.transaction { transaction in
            let meal = Meal(
                mealName: dto.mealName,
                mealType: dto.mealType ?? "Lunch",
                userID: userID
            )
            try await meal.save(on: transaction)
            let mealID = try meal.requireID()

            for item in dto.ingredients {
                guard let food = try await Food.query(on: transaction)
                    .filter(\.$id == item.foodId)
                    .filter(\.$user.$id == userID)
                    .first() else {
                    throw Abort(.notFound, reason: "Aliment introuvable dans votre stock.")
                }

                guard food.availableQuantity >= item.quantity else {
                    throw Abort(
                        .badRequest,
                        reason: "Stock insuffisant pour \(food.foodName) (disponible : \(Int(food.availableQuantity))g)."
                    )
                }

                let mealFood = MealFood(
                    mealID: mealID,
                    foodID: item.foodId,
                    quantity: item.quantity
                )
                try await mealFood.save(on: transaction)

                food.availableQuantity -= item.quantity
                try await food.update(on: transaction)
            }
        }

        return .created
    }
}
