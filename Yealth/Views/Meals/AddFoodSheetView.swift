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
    
    @AppStorage("authToken") private var authToken: String = ""
    
    @State private var searchText = ""
    @State private var vegetarianOnly = false
    @State private var selectedFood: FoodItem?
    @State private var quantityText = "100"
    
    private var filteredSavedFoods: [FoodItem] {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            return viewModel.savedFoods
        }
        return viewModel.savedFoods.filter {
            $0.foodName.localizedCaseInsensitiveContains(trimmed)
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)
                    
                    TextField(
                        viewModel.selectedTab == .myFood
                            ? "Rechercher sur Open Food Facts (ex: Riz...)"
                            : "Rechercher dans mes aliments enregistrés...",
                        text: $searchText
                    )
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .onSubmit {
                        if viewModel.selectedTab == .myFood {
                            Task {
                                await viewModel.searchFood(query: searchText, vegetarianOnly: vegetarianOnly)
                            }
                        }
                    }
                    
                    if !searchText.isEmpty {
                        Button {
                            searchText = ""
                            if viewModel.selectedTab == .myFood {
                                viewModel.searchResults = []
                            }
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .padding(12)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal)
                
                if viewModel.selectedTab == .myFood {
                    Toggle("Filtrer : Végétarien uniquement", isOn: $vegetarianOnly)
                        .font(.subheadline)
                        .tint(Color.blueDark)
                        .padding(.horizontal)
                        .onChange(of: vegetarianOnly) { _, _ in
                            Task {
                                await viewModel.searchFood(query: searchText, vegetarianOnly: vegetarianOnly)
                            }
                        }
                    
                    if viewModel.isSearching {
                        Spacer()
                        ProgressView("Recherche sur Open Food Facts...")
                        Spacer()
                    } else if let error = viewModel.errorMessage {
                        Spacer()
                        Text(error)
                            .foregroundStyle(.red)
                            .font(.subheadline)
                            .padding(.horizontal)
                        Spacer()
                    } else {
                        List(viewModel.searchResults) { food in
                            Button {
                                viewModel.saveFoodToCatalog(food)
                                dismiss()
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text(food.foodName)
                                            .font(.headline)
                                            .foregroundStyle(.primary)
                                        
                                        Text("\(Int(food.caloriesPer100g)) kcal · P: \(Int(food.proteinsPer100g))g · G: \(Int(food.carbsPer100g))g · L: \(Int(food.fatsPer100g))g (pour 100g)")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    
                                    Spacer()
                                    
                                    Image(systemName: "plus.circle.fill")
                                        .foregroundStyle(Color.blueMedium)
                                        .font(.title3)
                                }
                                .padding(.vertical, 4)
                            }
                        }
                        .listStyle(.plain)
                    }
                        } else {
                    if filteredSavedFoods.isEmpty {
                        Spacer()
                        Text("Aucun aliment enregistré trouvé.\nAjoutez d'abord des aliments dans l'onglet \"My food\".")
                            .multilineTextAlignment(.center)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal)
                        Spacer()
                    } else {
                        List(filteredSavedFoods) { food in
                            Button {
                                selectedFood = food
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text(food.foodName)
                                            .font(.headline)
                                            .foregroundStyle(.primary)
                                        
                                        Text("\(Int(food.caloriesPer100g)) kcal · P: \(Int(food.proteinsPer100g))g · G: \(Int(food.carbsPer100g))g · L: \(Int(food.fatsPer100g))g (pour 100g)")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    
                                    Spacer()
                                    
                                    Image(systemName: "plus.circle.fill")
                                        .foregroundStyle(Color.blueMedium)
                                        .font(.title3)
                                }
                                .padding(.vertical, 4)
                            }
                        }
                        .listStyle(.plain)
                    }
                }
            }
            .navigationTitle(viewModel.selectedTab == .myFood ? "Ajouter un aliment" : "Ajouter au repas")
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
                }
            }
            .alert("Quantité consommée (en g)", isPresented: Binding(
                get: { selectedFood != nil },
                set: { if !$0 { selectedFood = nil } }
            )) {
                TextField("Quantité (g)", text: $quantityText)
                    .keyboardType(.decimalPad)
                
                Button("Annuler", role: .cancel) {
                    selectedFood = nil
                }
                
                Button("Ajouter") {
                    if let food = selectedFood, let qty = Double(quantityText), qty > 0 {
                        Task {
                            await viewModel.addFoodToMeal(food, quantity: qty, token: authToken)
                            dismiss()
                        }
                    }
                }
            } message: {
                if let food = selectedFood {
                    Text("Combien de grammes de \(food.foodName) souhaitez-vous ajouter ?")
                }
            }
        }
    }
}
