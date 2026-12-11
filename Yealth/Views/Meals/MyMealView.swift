//
//  MyMealView.swift
//  Yealth
//
//  Created by Apprenant 87 on 28/11/2026.
//
import SwiftUI

struct MyMealView: View {
    @State private var viewModel = MealViewModel()
    @State private var showAddSheet = false

    var body: some View {
        ZStack(alignment: .top) {
            Color.whiteBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                MyMealHeaderView(title: viewModel.selectedTab.rawValue) {
                    showAddSheet = true
                }

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        MealTabSwitchView(selectedTab: $viewModel.selectedTab)

                        if viewModel.selectedTab == .myMeal {
                            mealsSection
                        } else {
                            foodsSection
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .padding(.bottom, 30)
                }
                .refreshable {
                    await viewModel.loadInitialData()
                }
            }
        }
        .sheet(isPresented: $showAddSheet) {
            AddFoodSheetView(viewModel: viewModel)
        }
        .task {
            await viewModel.loadInitialData()
        }
    }

    private var mealsSection: some View {
        Group {
            MealOverviewCardView(
                totalCalories: viewModel.totalAllMealsCalories,
                mealsCount: viewModel.meals.count,
                totalWeight: viewModel.totalAllMealsWeight
            )

            VStack(alignment: .leading, spacing: 14) {
                Text("Meals log")
                    .font(.headline)
                    .foregroundStyle(.primary)

                ForEach(viewModel.meals) { meal in
                    MealCardView(meal: meal)
                }
            }
        }
    }

    private var foodsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Available foods")
                .font(.headline)

            ForEach(viewModel.availableFoods) { food in
                FoodCatalogCard(food: food)
            }
        }
    }
}

#Preview {
    MyMealView()
}
