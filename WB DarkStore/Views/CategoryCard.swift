//
//  Untitled.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 05.07.2026.
//

import SwiftUI

struct CategoryCard: View {
    let category: Components.Schemas.Category

    var body: some View {
        VStack(spacing: 6) {
            GeometryReader { geo in
                AsyncImage(url: URL(string: category.image)) { image in
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(width: geo.size.width, height: 80)
                        .clipped()
                } placeholder: {
                    Color.gray.opacity(0.15)
                        .frame(width: geo.size.width, height: 80)
                }
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .frame(height: 80)

            Text(category.name)
                .font(.caption)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
    }
}
