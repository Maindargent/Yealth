import Fluent
import Vapor

func routes(_ app: Application) throws {
    app.get { req async in
        "Yealth API is running!"
    }

    try app.register(collection: AuthController())

    let protected = app.grouped(User.authenticator(), User.guardMiddleware())
    try protected.register(collection: FoodController())
    try protected.register(collection: MealController())
}
