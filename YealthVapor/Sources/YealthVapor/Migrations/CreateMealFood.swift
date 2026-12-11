//
//  CreateMealFood.swift
//  YealthVapor
//
//  Created by Apprenant 87 on 11/12/2026.
//

import Fluent

struct CreateMealFood: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema("meal_foods")
            .id()
            .field("meal_id", .uuid, .required, .references("meals", "id", onDelete: .cascade))
            .field("food_id", .uuid, .required, .references("foods", "id", onDelete: .cascade))
            .field("quantity", .double, .required)
            .unique(on: "meal_id", "food_id")
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema("meal_foods").delete()
    }
}
