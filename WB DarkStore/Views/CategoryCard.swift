//
//  Untitled.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 05.07.2026.
//

import SwiftUI
import DesignSystem

struct CategoryCard: View {
    let category: Category

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            AsyncImage(url: URL(string: category.image)) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                Color.clear
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            LinearGradient(
                colors: [Color.white.opacity(0.65), Color.white.opacity(0)],
                startPoint: .bottom,
                endPoint: .top
            )
            .frame(height: 80)
            .frame(maxWidth: .infinity)

            Text(category.name)
                .font(DSTypography.tabItem)
                .fontWeight(.semibold)
                .multilineTextAlignment(.leading)
                .lineLimit(2)
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
        }
        .frame(height: 120)
        .frame(maxWidth: .infinity)
        .clipped()
        .background(DSColors.secondaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 2)
        .shadow(color: .black.opacity(0.08), radius: 4, x: 0, y: 2)
    }
}
