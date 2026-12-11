import Fluent
import Vapor

final class Food: Model, Content, @unchecked Sendable {
    static let schema = "foods"

    @ID(key: .id)
    var id: UUID?

    @Field(key: "food_name")
    var foodName: String

    @Field(key: "calories_per_100g")
    var caloriesPer100g: Double

    @Field(key: "proteins_per_100g")
    var proteinsPer100g: Double

    @Field(key: "carbs_per_100g")
    var carbsPer100g: Double

    @Field(key: "fats_per_100g")
    var fatsPer100g: Double

    @Field(key: "available_quantity")
    var availableQuantity: Double

    @OptionalField(key: "off_barcode")
    var offBarcode: String?

    @Parent(key: "creator_user_id")
    var user: User

    @Siblings(through: MealFood.self, from: \.$food, to: \.$meal)
    var meals: [Meal]

    init() {}

    init(
        id: UUID? = nil,
        foodName: String,
        caloriesPer100g: Double,
        proteinsPer100g: Double,
        carbsPer100g: Double,
        fatsPer100g: Double,
        availableQuantity: Double,
        offBarcode: String? = nil,
        userID: UUID
    ) {
        self.id = id
        self.foodName = foodName
        self.caloriesPer100g = caloriesPer100g
        self.proteinsPer100g = proteinsPer100g
        self.carbsPer100g = carbsPer100g
        self.fatsPer100g = fatsPer100g
        self.availableQuantity = availableQuantity
        self.offBarcode = offBarcode
        self.$user.id = userID
    }
}
