//
//  MainTabView.swift
//  Yealth
//
//  Created by Apprenant 87 on 11/12/2026.
//

import SwiftUI

enum AppTab: Hashable {
    case activities
    case meals
    case goals
    case profile
}

struct MainTabView: View {
    @State private var selectedTab: AppTab = .meals

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Activities", systemImage: "figure.run", value: .activities) {
                ComingSoonView(
                    title: "Activities",
                    icon: "figure.run",
                    description: "Le suivi de vos entraînements et dépenses caloriques arrive bientôt."
                ) {
                    selectedTab = .meals
                }
            }

            Tab("Meals", systemImage: "fork.knife", value: .meals) {
                MyMealView()
            }

            Tab("Goals", systemImage: "target", value: .goals) {
                ComingSoonView(
                    title: "Goals",
                    icon: "target",
                    description: "La configuration de vos objectifs caloriques et macronutriments arrive bientôt."
                ) {
                    selectedTab = .meals
                }
            }

            Tab("Profile", systemImage: "person.crop.circle", value: .profile) {
                ComingSoonView(
                    title: "Profile",
                    icon: "person.crop.circle",
                    description: "La gestion de votre compte et de vos préférences arrive bientôt."
                ) {
                    selectedTab = .meals
                }
            }
        }
        .tint(Color.blueDark)
    }
}

struct ComingSoonView: View {
    let title: String
    let icon: String
    let description: String
    let onGoToMeals: () -> Void

    var body: some View {
        ContentUnavailableView {
            Label(title, systemImage: icon)
                .foregroundStyle(Color.blueDark)
        } description: {
            Text(description)
        } actions: {
            Button("Aller vers Meals", action: onGoToMeals)
                .buttonStyle(.borderedProminent)
                .tint(Color.blueDark)
        }
        .background(Color.whiteBackground.ignoresSafeArea())
    }
}

#Preview {
    MainTabView()
}
