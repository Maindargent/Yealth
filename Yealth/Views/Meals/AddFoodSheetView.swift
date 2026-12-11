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
    @State private var foodToStock: FoodItem?
    @State private var stockQuantityText = "200"
    
    @State private var mealName: String = ""
    @State private var hasConfirmedMealName = false
    @State private var draftEntries: [MealFoodEntry] = []
    @State private var selectedFoodForMeal: FoodItem?
    @State private var mealQuantityText = "100"
    
    private var filteredAvailableFoods: [FoodItem] {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        let base = viewModel.availableFoods
        if trimmed.isEmpty { return base }
        return base.filter { $0.foodName.localizedCaseInsensitiveContains(trimmed) }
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
                        addStockView
                    } else {
                        if !hasConfirmedMealName {
                            mealNameStepView
                        } else {
                            selectFoodsForMealStepView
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
                        if let food = selectedFoodForMeal,
                           let qty = Double(mealQuantityText),
                           qty > 0 {
                            let maxAllowed = remainingStock(for: food)
                            let finalQty = min(qty, maxAllowed)
                            
                            if finalQty > 0 {
                                if let existingIdx = draftEntries.firstIndex(where: { $0.food.id == food.id }) {
                                    let updatedQty = draftEntries[existingIdx].quantity + finalQty
                                    draftEntries[existingIdx] = MealFoodEntry(id: draftEntries[existingIdx].id, food: food, quantity: updatedQty)
                                } else {
                                    draftEntries.append(MealFoodEntry(id: UUID(), food: food, quantity: finalQty))
                                }
                            }
                            selectedFoodForMeal = nil
                        }
                    }
                } message: {
                    if let food = selectedFoodForMeal {
                        Text("Stock disponible : \(Int(remainingStock(for: food)))g de \(food.foodName).")
                    }
                }
            }
        }
    
    private var navigationTitle: String {
        if viewModel.selectedTab == .myFood {
            return "Ajouter au stock"
        }
        return hasConfirmedMealName ? mealName : "Nouveau repas"
    }
    
    private var addStockView: some View {
        VStack(spacing: 16) {
            searchBar(placeholder: "Rechercher sur Open Food Facts (ex: Poulet...)")
            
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
                        stockQuantityText = "200"
                        foodToStock = food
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
    
    private var mealNameStepView: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Image(systemName: "fork.knife.circle.fill")
                .font(.system(size: 56))
                .foregroundStyle(Color.blueMedium)
            
            VStack(spacing: 8) {
                Text("Nom de votre repas")
                    .font(.title3.bold())
                
                Text("Donnez un nom à votre plat avant de sélectionner vos ingrédients disponibles.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }
            
            TextField("Ex: Poulet mayonnaise, Riz dinde...", text: $mealName)
                .padding(14)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal, 24)
            
            Button {
                withAnimation {
                    hasConfirmedMealName = true
                }
            } label: {
                Text("Choisir les ingrédients")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(mealName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color.gray : Color.blueDark)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .disabled(mealName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .padding(.horizontal, 24)
            
            Spacer()
        }
    }
    
    private var selectFoodsForMealStepView: some View {
        VStack(spacing: 14) {
            searchBar(placeholder: "Filtrer mes aliments disponibles...")
                        if !draftEntries.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Ingrédients dans \(mealName) (\(draftEntries.count)) :")
                        .font(.caption.bold())
                        .foregroundStyle(Color.blueDark)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(draftEntries) { entry in
                                HStack(spacing: 6) {
                                    Text("\(entry.food.foodName) (\(Int(entry.quantity))g)")
                                        .font(.caption.weight(.medium))
                                    
                                    Button {
                                        draftEntries.removeAll { $0.id == entry.id }
                                    } label: {
                                        Image(systemName: "xmark.circle.fill")
                                            .font(.caption)
                                    }
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(Color.blueLight)
                                .foregroundStyle(Color.blueDark)
                                .clipShape(Capsule())
                            }
                        }
                    }
                }
                .padding(.horizontal)
            }
            
            if filteredAvailableFoods.isEmpty {
                Spacer()
                Text("Aucun aliment disponible en stock.\nAjoutez d'abord des aliments avec leur quantité dans \"My food\".")
                    .multilineTextAlignment(.center)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)
                Spacer()
            } else {
                List(filteredAvailableFoods) { food in
                    let left = remainingStock(for: food)
                    
                    Button {
                        mealQuantityText = "\(Int(min(100, left)))"
                        selectedFoodForMeal = food
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(food.foodName)
                                        .font(.headline)
                                        .foregroundStyle(.primary)
                                    
                                    Spacer()
                                    
                                    Text("Dispo : \(Int(left))g")
                                        .font(.caption.bold())
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 3)
                                        .background(left > 0 ? Color.blueLight : Color.red.opacity(0.15))
                                        .foregroundStyle(left > 0 ? Color.blueDark : .red)
                                        .clipShape(Capsule())
                                }
                                
                                Text("\(Int(food.caloriesPer100g)) kcal · P: \(Int(food.proteinsPer100g))g · G: \(Int(food.carbsPer100g))g · L: \(Int(food.fatsPer100g))g (pour 100g)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .disabled(left <= 0)
                }
                .listStyle(.plain)
            }
        }
    }
    
    private func searchBar(placeholder: String) -> some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            
            TextField(placeholder, text: $searchText)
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
    }
}
