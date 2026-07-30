//
//  ProductCard.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 02.07.2026.
//

import SwiftUI
import DesignSystem

struct ProductCard: View {
    let product: ProductPreview
    let width: CGFloat
    let onAddToCart: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            imageSection
            priceText
            nameText
            ratingRow
            addToCartButton
        }
        .frame(width: width, alignment: .leading)
    }
    
    private var imageSection: some View {
        ZStack(alignment: .topTrailing) {
            AsyncImage(url: URL(string: product.image)) { image in
                image
                    .resizable()
                    .scaledToFill()
                    .frame(width: width, height: 256)
                    .clipped()
            } placeholder: {
                DSColors.secondaryBackground
                    .frame(width: width, height: 256)
            }
            favoriteIcon
        }
        .frame(width: width, height: 256)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
    
    private var favoriteIcon: some View {
        Image(systemName: product.isFavorite ? "heart.fill" : "heart")
            .foregroundColor(product.isFavorite ? DSColors.favorite : .white)
            .padding(8)
            .background(.ultraThinMaterial, in: Circle())
            .padding(6)
    }
    
    private var priceText: some View {
        Text("\(product.price) ₽")
            .font(DSTypography.headline)
    }
    
    private var nameText: some View {
        Text("\(product.name)  \(Int(product.weight))г")
            .font(DSTypography.caption)
            .foregroundColor(DSColors.secondaryText)
            .lineLimit(1)
    }
    
    private var ratingRow: some View {
        HStack(spacing: 4) {
            Image(systemName: "star.fill")
                .font(.system(size: 10))
                .foregroundColor(.yellow)
            Text(String(format: "%.1f", product.rating))
            Image(systemName: "bubble.left.fill")
                .font(.system(size: 10))
            Text("\(product.reviewCount)")
        }
        .font(DSTypography.caption)
        .foregroundColor(DSColors.secondaryText)
    }
    
    private var addToCartButton: some View {
        Button(action: onAddToCart) {
            Text("В корзину")
                .font(DSTypography.caption)
                .foregroundColor(DSColors.text)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(DSColors.favorite.opacity(0.15))
                .clipShape(Capsule())
        }
    }
}
