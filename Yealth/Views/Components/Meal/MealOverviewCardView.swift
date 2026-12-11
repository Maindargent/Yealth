import SwiftUI

struct MealOverviewCardView: View {
    let totalCalories: Int
    let mealsCount: Int
    let totalWeight: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("meal overview")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.blueDark)

            HStack(alignment: .firstTextBaseline) {
                Text("\(totalCalories)")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundStyle(Color.blueDark)

                Text("calories")
                    .font(.subheadline)
                    .foregroundStyle(Color.blueDark)

                Spacer()

                Text("\(mealsCount) meals · \(totalWeight)g")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(Color.blueDark)
            }
        }
        .padding(20)
        .background(Color.blueLight)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}
