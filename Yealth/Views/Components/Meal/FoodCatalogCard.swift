//
//  FoodCatalogCard.swift
//  Yealth
//
//  Created by Apprenant 87 on 11/12/2026.
//

import SwiftUI

struct FoodCatalogCard: View {
    let food: FoodItem

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(food.foodName)
                    .font(.headline)
                Spacer()
                Text("Dispo : \(Int(food.availableQuantity))g")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(Color.blueMedium)
            }

            Divider()
                .overlay(Color.blueLight.opacity(0.6))

            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text("glucide : \(Int(food.carbsPer100g))g")
                        .font(.subheadline)
                    Text("calorie : \(Int(food.caloriesPer100g))")
                        .font(.subheadline.bold())
                        .foregroundStyle(Color.blueDark)
                }
                Spacer()
                VStack(alignment: .leading, spacing: 6) {
                    Text("lipide : \(Int(food.fatsPer100g))g")
                        .font(.subheadline)
                    Text("protein : \(Int(food.proteinsPer100g))g")
                        .font(.subheadline)
                }
                .padding(.trailing, 24)
            }
        }
        .padding(16)
        .background(Color.whiteBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.blueLight, lineWidth: 1.2)
        )
    }
}
