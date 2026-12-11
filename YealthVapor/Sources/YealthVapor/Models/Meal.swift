import Fluent
import Vapor

final class Meal: Model, Content, @unchecked Sendable {
    static let schema = "meals"

    @ID(key: .id)
    var id: UUID?

    @Field(key: "meal_name")
    var mealName: String

    @Field(key: "meal_type")
    var mealType: String

    @Timestamp(key: "meal_date", on: .create)
    var mealDate: Date?

    @Parent(key: "user_id")
    var user: User

    @Children(for: \.$meal)
    var entries: [MealFood]

    init() {}

    init(id: UUID? = nil, mealName: String, mealType: String = "Lunch", userID: UUID) {
        self.id = id
        self.mealName = mealName
        self.mealType = mealType
        self.$user.id = userID
    }
}
