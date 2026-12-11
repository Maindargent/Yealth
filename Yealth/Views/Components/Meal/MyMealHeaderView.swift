//
//  MyMealHeaderView.swift
//  Yealth
//
//  Created by Apprenant 87 on 11/12/2026.
//

import SwiftUI

struct MyMealHeaderView: View {
    let title: String
    let onAddTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Yealth")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white.opacity(0.85))

            HStack {
                Text(title)
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)

                Spacer()

                Button(action: onAddTap) {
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
}
