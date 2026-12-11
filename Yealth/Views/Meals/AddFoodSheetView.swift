//
//  AddFoodSheetView.swift
//  Yealth
//
//  Created by Apprenant 87 on 28/11/2026.
//
import SwiftUI

struct AddFoodSheetView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: MealViewModel

    @State private var searchText = ""
    @State private var vegetarianOnly = false
    @State private var foodToStock: FoodItem?
    @State private var stockQuantityText = "200"

    @State private var mealName = ""
    @State private var hasConfirmedMealName = false
    @State private var draftEntries: [MealFoodEntry] = []
    @State private var selectedFoodForMeal: FoodItem?
    @State private var mealQuantityText = "100"

    private var navigationTitle: String {
        if viewModel.selectedTab == .myFood { return "Ajouter au stock" }
        return hasConfirmedMealName ? mealName : "Nouveau repas"
    }

    private func remainingStock(for food: FoodItem) -> Double {
        let alreadyInDraft = draftEntries
            .filter { $0.food.id == food.id }
            .reduce(0) { $0 + $1.quantity }
        return max(0, food.availableQuantity - alreadyInDraft)
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.selectedTab == .myFood {
                    AddStockContentView(
                        viewModel: viewModel,
                        searchText: $searchText,
                        vegetarianOnly: $vegetarianOnly
                    ) { food in
                        stockQuantityText = "200"
                        foodToStock = food
                    }
                } else if !hasConfirmedMealName {
                    MealNameStepView(mealName: $mealName) {
                        hasConfirmedMealName = true
                    }
                } else {
                    SelectMealFoodsStepView(
                        mealName: mealName,
                        availableFoods: viewModel.availableFoods,
                        searchText: $searchText,
                        draftEntries: $draftEntries
                    ) { food, remaining in
                        mealQuantityText = "\(Int(min(100, remaining)))"
                        selectedFoodForMeal = food
                    }
                }
            }
            .navigationTitle(navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fermer") { dismiss() }
                }

                if viewModel.selectedTab == .myFood {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Chercher") {
                            Task {
                                await viewModel.searchFood(query: searchText, vegetarianOnly: vegetarianOnly)
                            }
                        }
                    }
                } else if hasConfirmedMealName {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Valider") {
                            Task {
                                await viewModel.createMeal(
                                    mealName: mealName.trimmingCharacters(in: .whitespacesAndNewlines),
                                    entries: draftEntries
                                )
                                dismiss()
                            }
                        }
                        .disabled(draftEntries.isEmpty)
                    }
                }
            }
            .alert("Quantité disponible (en g)", isPresented: Binding(
                get: { foodToStock != nil },
                set: { if !$0 { foodToStock = nil } }
            )) {
                TextField("Quantité en stock (g)", text: $stockQuantityText)
                    .keyboardType(.decimalPad)

                Button("Annuler", role: .cancel) { foodToStock = nil }

                Button("Enregistrer") {
                    if let food = foodToStock, let qty = Double(stockQuantityText), qty > 0 {
                        Task {
                            await viewModel.addStockToCatalog(food, quantity: qty)
                            dismiss()
                        }
                    }
                }
            } message: {
                if let food = foodToStock {
                    Text("Combien de grammes de \(food.foodName) avez-vous en stock ?")
                }
            }
            .alert("Quantité utilisée (en g)", isPresented: Binding(
                get: { selectedFoodForMeal != nil },
                set: { if !$0 { selectedFoodForMeal = nil } }
            )) {
                TextField("Quantité (g)", text: $mealQuantityText)
                    .keyboardType(.decimalPad)

                Button("Annuler", role: .cancel) { selectedFoodForMeal = nil }

                Button("Ajouter au plat") {
                    appendSelectedFoodToDraft()
                }
            } message: {
                if let food = selectedFoodForMeal {
                    Text("Stock disponible : \(Int(remainingStock(for: food)))g de \(food.foodName).")
                }
            }
        }
    }

    private func appendSelectedFoodToDraft() {
        guard let food = selectedFoodForMeal,
              let qty = Double(mealQuantityText),
              qty > 0 else { return }

        let finalQty = min(qty, remainingStock(for: food))
        if finalQty > 0 {
            if let existingIdx = draftEntries.firstIndex(where: { $0.food.id == food.id }) {
                let updatedQty = draftEntries[existingIdx].quantity + finalQty
                draftEntries[existingIdx] = MealFoodEntry(
                    id: draftEntries[existingIdx].id,
                    food: food,
                    quantity: updatedQty
                )
            } else {
                draftEntries.append(MealFoodEntry(id: UUID(), food: food, quantity: finalQty))
            }
        }
        selectedFoodForMeal = nil
    }
}
