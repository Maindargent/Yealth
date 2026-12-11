//
//  AuthController.swift
//  YealthVapor
//
//  Created by Apprenant 87 on 11/12/2026.
//

import Fluent
import Vapor

struct RegisterRequestDTO: Content {
    let firstName: String
    let lastName: String
    let email: String
    let password: String
}

struct AuthController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let users = routes.grouped("users")
        users.post("register", use: register)
    }

    @Sendable
    func register(req: Request) async throws -> User {
        let dto = try req.content.decode(RegisterRequestDTO.self)
        let hash = try Bcrypt.hash(dto.password)

        let user = User(
            lastName: dto.lastName,
            firstName: dto.firstName,
            email: dto.email,
            passwordHash: hash
        )
        try await user.save(on: req.db)
        return user
    }
}
