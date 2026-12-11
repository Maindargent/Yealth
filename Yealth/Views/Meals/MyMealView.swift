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
                headerView
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        segmentedSwitchView
                        
                        if viewModel.selectedTab == .myMeal {
                            mealOverviewCard
                            
                            VStack(alignment: .leading, spacing: 14) {
                                Text("Meals log")
                                    .font(.headline)
                                    .foregroundStyle(.primary)
                                
                                ForEach(viewModel.meals) { meal in
                                    MealCardView(meal: meal)
                                }
                            }
                        } else {
                            VStack(alignment: .leading, spacing: 14) {
                                Text("Available foods")
                                    .font(.headline)
                                
                                ForEach(viewModel.availableFoods) { food in
                                    FoodCatalogCard(food: food)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .padding(.bottom, 30)
                }
            }
        }
        .sheet(isPresented: $showAddSheet) {
            AddFoodSheetView(viewModel: viewModel)
        }
    }
        
    private var headerView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Yealth")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white.opacity(0.85))
            
            HStack {
                Text(viewModel.selectedTab.rawValue)
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)
                
                Spacer()
                
                Button {
                    showAddSheet = true
                } label: {
                    Text("Add +")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 22)
                        .padding(.vertical, 10)
                        .background(Color.blueMedium)
                        .clipShape(Capsule())
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
        .padding(.bottom, 26)
        .background(
            Color.blueDark
                .clipShape(
                    UnevenRoundedRectangle(
                        bottomLeadingRadius: 32,
                        bottomTrailingRadius: 32
                    )
                )
                .ignoresSafeArea(edges: .top)
        )
    }
    
    private var segmentedSwitchView: some View {
        HStack(spacing: 0) {
            ForEach(MealTabSelection.allCases, id: \.self) { tab in
                Button {
                    withAnimation(.snappy) {
                        viewModel.selectedTab = tab
                    }
                } label: {
                    Text(tab.rawValue)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(viewModel.selectedTab == tab ? .white : Color.blueDark)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            Capsule()
                                .fill(viewModel.selectedTab == tab ? Color.blueDark : Color.clear)
                        )
                }
            }
        }
        .padding(4)
        .background(
            Capsule()
                .fill(Color.blueLight.opacity(0.25))
                .overlay(Capsule().stroke(Color.blueLight, lineWidth: 1))
        )
        .padding(.horizontal, 28)
    }
    
    private var mealOverviewCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("meal overview")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.blueDark)
            
            HStack(alignment: .firstTextBaseline) {
                Text("\(viewModel.totalAllMealsCalories)")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundStyle(Color.blueDark)
                
                Text("calories")
                    .font(.subheadline)
                    .foregroundStyle(Color.blueDark)
                
                Spacer()
                
                Text("\(viewModel.meals.count) meals · \(viewModel.totalAllMealsWeight)g")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(Color.blueDark)
            }
        }
        .padding(20)
        .background(Color.blueLight)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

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

#Preview {
    MyMealView()
}
