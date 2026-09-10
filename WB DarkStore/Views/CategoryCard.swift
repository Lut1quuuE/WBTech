//
//  Untitled.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 05.07.2026.
//

import DesignSystem
import SwiftUI

struct CategoryCard: View {
    let category: Category

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            image
            gradient
            categoryName
        }
        .frame(height: 120)
        .frame(maxWidth: .infinity)
        .clipped()
        .background(DSColors.secondaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: DSRadius.medium))
        .padding(.horizontal, 2)
        .shadow(color: .black.opacity(0.08), radius: 4, x: 0, y: 2)
    }

    private var image: some View {
        DSRemoteImage(url: URL(string: category.image)) {
            Color.clear
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var gradient: some View {
        LinearGradient(
            colors: [Color.white.opacity(0.65), Color.white.opacity(0)],
            startPoint: .bottom,
            endPoint: .top
        )
        .frame(height: 80)
        .frame(maxWidth: .infinity)
    }

    private var categoryName: some View {
        Text(category.name)
            .font(DSTypography.tabItem)
            .fontWeight(.semibold)
            .multilineTextAlignment(.leading)
            .lineLimit(2)
            .padding(.horizontal, DSSpacing.m)
            .padding(.bottom, DSSpacing.m)
    }
}
