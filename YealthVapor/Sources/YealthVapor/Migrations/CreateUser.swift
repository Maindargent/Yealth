//
//  CreateUser.swift
//  YealthVapor
//
//  Created by Apprenant 87 on 11/12/2026.
//

import Fluent

struct CreateUser: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema("users")
            .id()
            .field("last_name", .string, .required)
            .field("first_name", .string, .required)
            .field("email", .string, .required)
            .field("password_hash", .string, .required)
            .field("height", .double)
            .field("weight", .double)
            .field("dietary_preference", .string)
            .field("created_at", .datetime)
            .unique(on: "email")
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema("users").delete()
    }
}
