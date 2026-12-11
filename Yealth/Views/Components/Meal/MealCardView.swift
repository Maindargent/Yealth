//
//  MealCardView.swift
//  Yealth
//
//  Created by Apprenant 87 on 11/12/2026.
//

import SwiftUI

struct MealCardView: View {
    let meal: Meal

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(meal.mealName)
                    .font(.headline)
                    .foregroundStyle(.primary)

                Spacer()

                Text("\(meal.totalCalories) kcal · \(meal.totalWeight)g")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(Color.blueDark)
            }

            Divider()
                .overlay(Color.blueLight.opacity(0.6))

            VStack(alignment: .leading, spacing: 8) {
                ForEach(meal.entries) { entry in
                    HStack {
                        Text("• \(entry.food.foodName)")
                            .font(.subheadline)
                        Spacer()
                        Text("\(Int(entry.quantity))g (\(entry.totalCalories) kcal)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.8))
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.blueLight, lineWidth: 1.2)
        )
    }
}
