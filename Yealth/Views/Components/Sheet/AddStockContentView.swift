//
//  AddStockContentView 2.swift
//  Yealth
//
//  Created by Apprenant 87 on 11/12/2026.
//

import SwiftUI

struct AddStockContentView: View {
    @Bindable var viewModel: MealViewModel
    @Binding var searchText: String
    @Binding var vegetarianOnly: Bool
    let onSelectFood: (FoodItem) -> Void

    var body: some View {
        VStack(spacing: 16) {
            FoodSearchBar(
                placeholder: "Rechercher sur Open Food Facts (ex: Poulet...)",
                text: $searchText,
                onSubmit: {
                    Task {
                        await viewModel.searchFood(query: searchText, vegetarianOnly: vegetarianOnly)
                    }
                },
                onClear: {
                    viewModel.searchResults = []
                }
            )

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
                        onSelectFood(food)
                    } label: {
                        FoodMacroRow(food: food, showAddIcon: true)
                    }
                }
                .listStyle(.plain)
            }
        }
    }
}
