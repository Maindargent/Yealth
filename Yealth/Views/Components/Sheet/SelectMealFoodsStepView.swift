//
//  SelectMealFoodsStepView.swift
//  Yealth
//
//  Created by Apprenant 87 on 11/12/2026.
//

import SwiftUI

struct SelectMealFoodsStepView: View {
    let mealName: String
    let availableFoods: [FoodItem]
    @Binding var searchText: String
    @Binding var draftEntries: [MealFoodEntry]
    let onSelectFood: (FoodItem, Double) -> Void

    private var filteredFoods: [FoodItem] {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return availableFoods }
        return availableFoods.filter { $0.foodName.localizedCaseInsensitiveContains(trimmed) }
    }

    private func remainingStock(for food: FoodItem) -> Double {
        let alreadyInDraft = draftEntries
            .filter { $0.food.id == food.id }
            .reduce(0) { $0 + $1.quantity }
        return max(0, food.availableQuantity - alreadyInDraft)
    }

    var body: some View {
        VStack(spacing: 14) {
            FoodSearchBar(
                placeholder: "Filtrer mes aliments disponibles...",
                text: $searchText
            )

            DraftIngredientsStrip(mealName: mealName, entries: $draftEntries)

            if filteredFoods.isEmpty {
                Spacer()
                Text("Aucun aliment disponible en stock.\nAjoutez d'abord des aliments avec leur quantité dans \"My food\".")
                    .multilineTextAlignment(.center)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)
                Spacer()
            } else {
                List(filteredFoods) { food in
                    let left = remainingStock(for: food)

                    Button {
                        onSelectFood(food, left)
                    } label: {
                        FoodMacroRow(food: food, remainingStock: left)
                    }
                    .disabled(left <= 0)
                }
                .listStyle(.plain)
            }
        }
    }
}
