//
//  ProductCard.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 02.07.2026.
//

import SwiftUI

struct ProductCard: View {
    let product: Components.Schemas.ProductPreview

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {

            GeometryReader { geo in
                AsyncImage(url: URL(string: product.image)) { image in
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(width: geo.size.width, height: 100)
                        .clipped()
                } placeholder: {
                    Color.gray.opacity(0.15)
                        .frame(width: geo.size.width, height: 100)
                }
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .frame(height: 100)

            Text(product.name)
                .font(.caption)
                .lineLimit(2)

            Text("\(product.price) ₽")
                .font(.caption)
                .fontWeight(.semibold)
        }
    }
}
