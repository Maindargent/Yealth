//
//  User.swift
//  YealthVapor
//
//  Created by Apprenant 87 on 11/12/2026.
//

import Fluent
import Vapor

final class User: Model, Content, ModelAuthenticatable, @unchecked Sendable {
    static let schema = "users"

    // Configuration requise par Vapor Auth
    static let usernameKey: KeyPath<User, Field<String>> = \.$email
    static let passwordHashKey: KeyPath<User, Field<String>> = \.$passwordHash

    @ID(key: .id)
    var id: UUID?

    @Field(key: "last_name")
    var lastName: String

    @Field(key: "first_name")
    var firstName: String

    @Field(key: "email")
    var email: String

    @Field(key: "password_hash")
    var passwordHash: String

    @OptionalField(key: "height")
    var height: Double?

    @OptionalField(key: "weight")
    var weight: Double?

    @OptionalField(key: "dietary_preference")
    var dietaryPreference: String?

    @Timestamp(key: "created_at", on: .create)
    var createdAt: Date?

    @Children(for: \.$user)
    var meals: [Meal]

    @Children(for: \.$user)
    var foods: [Food]

    init() {}

    init(
        id: UUID? = nil,
        lastName: String,
        firstName: String,
        email: String,
        passwordHash: String,
        height: Double? = nil,
        weight: Double? = nil,
        dietaryPreference: String? = nil
    ) {
        self.id = id
        self.lastName = lastName
        self.firstName = firstName
        self.email = email
        self.passwordHash = passwordHash
        self.height = height
        self.weight = weight
        self.dietaryPreference = dietaryPreference
    }

    func verify(password: String) throws -> Bool {
        try Bcrypt.verify(password, created: self.passwordHash)
    }
}
