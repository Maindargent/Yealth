import SwiftUI

struct FoodMacroRow: View {
    let food: FoodItem
    var remainingStock: Double? = nil
    var showAddIcon: Bool = false

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(food.foodName)
                        .font(.headline)
                        .foregroundStyle(.primary)

                    if let stock = remainingStock {
                        Spacer()
                        Text("Dispo : \(Int(stock))g")
                            .font(.caption.bold())
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(stock > 0 ? Color.blueLight : Color.red.opacity(0.15))
                            .foregroundStyle(stock > 0 ? Color.blueDark : .red)
                            .clipShape(Capsule())
                    }
                }

                Text("\(Int(food.caloriesPer100g)) kcal · P: \(Int(food.proteinsPer100g))g · G: \(Int(food.carbsPer100g))g · L: \(Int(food.fatsPer100g))g (pour 100g)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if showAddIcon {
                Spacer()
                Image(systemName: "plus.circle.fill")
                    .foregroundStyle(Color.blueMedium)
                    .font(.title3)
            }
        }
        .padding(.vertical, 4)
    }
}
