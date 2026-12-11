//
//  CreateFood.swift
//  YealthVapor
//
//  Created by Apprenant 87 on 11/12/2026.
//

import Fluent

struct CreateFood: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema("foods")
            .id()
            .field("food_name", .string, .required)
            .field("calories_per_100g", .double, .required)
            .field("proteins_per_100g", .double, .required)
            .field("carbs_per_100g", .double, .required)
            .field("fats_per_100g", .double, .required)
            .field("available_quantity", .double, .required)
            .field("off_barcode", .string)
            .field("creator_user_id", .uuid, .required, .references("users", "id", onDelete: .cascade))
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema("foods").delete()
    }
}
