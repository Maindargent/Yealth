//
//  Untitled.swift
//  YealthVapor
//
//  Created by Apprenant 87 on 11/12/2026.
//

import Fluent

struct CreateMeal: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema("meals")
            .id()
            .field("meal_name", .string, .required)
            .field("meal_type", .string, .required)
            .field("meal_date", .datetime)
            .field("user_id", .uuid, .required, .references("users", "id", onDelete: .cascade))
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema("meals").delete()
    }
}
