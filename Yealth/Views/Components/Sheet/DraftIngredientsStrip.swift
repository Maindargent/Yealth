//
//  DraftIngredientsStrip .swift
//  Yealth
//
//  Created by Apprenant 87 on 11/12/2026.
//
import SwiftUI

struct DraftIngredientsStrip: View {
    let mealName: String
    @Binding var entries: [MealFoodEntry]

    var body: some View {
        if !entries.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Text("Ingrédients dans \(mealName) (\(entries.count)) :")
                    .font(.caption.bold())
                    .foregroundStyle(Color.blueDark)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(entries) { entry in
                            HStack(spacing: 6) {
                                Text("\(entry.food.foodName) (\(Int(entry.quantity))g)")
                                    .font(.caption.weight(.medium))

                                Button {
                                    entries.removeAll { $0.id == entry.id }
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
    }
}
