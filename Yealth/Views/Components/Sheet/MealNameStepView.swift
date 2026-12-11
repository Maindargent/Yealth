//
//  MealNameStepView.swift
//  Yealth
//
//  Created by Apprenant 87 on 11/12/2026.
//

import SwiftUI

struct MealNameStepView: View {
    @Binding var mealName: String
    let onContinue: () -> Void

    private var isNameValid: Bool {
        !mealName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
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
                    onContinue()
                }
            } label: {
                Text("Choisir les ingrédients")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(isNameValid ? Color.blueDark : Color.gray)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .disabled(!isNameValid)
            .padding(.horizontal, 24)

            Spacer()
        }
    }
}
