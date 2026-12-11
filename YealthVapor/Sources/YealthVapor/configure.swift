import Fluent
import FluentMySQLDriver
public import Vapor

public func configure(_ app: Application) async throws {
    // 1. Connexion à MySQL
    app.databases.use(
        .mysql(
            hostname: "127.0.0.1",
            port: 3306,
            username: "root",
            password: "",
            database: "yealth_db"
        ),
        as: .mysql
    )

    // 2. Déclaration des migrations dans l'ordre
    app.migrations.add(CreateUser())
    app.migrations.add(CreateFood())
    app.migrations.add(CreateMeal())
    app.migrations.add(CreateMealFood())

    // 3. Exécution automatique des migrations au démarrage (pratique en dev)
    try await app.autoMigrate()

    // 4. Enregistrement des routes
    try routes(app)
}
