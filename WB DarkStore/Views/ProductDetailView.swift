//
//  ProductDetailView.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 18.07.2026.
//

import SwiftUI

struct ProductDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var productsService: ProductsService
    @State private var cartService: CartService
    let productId: String

    init(client: Client, productId: String) {
        self.productId = productId
        _productsService = State(initialValue: ProductsService(client: client))
        _cartService = State(initialValue: CartService(client: client))
    }

    var body: some View {
        ScrollView {
            if let product = productsService.selectedProduct {
                VStack(alignment: .leading, spacing: 0) {
                    AsyncImage(url: URL(string: product.image)) { image in
                        image
                            .resizable()
                            .scaledToFill()
                    } placeholder: {
                        DSColors.secondaryBackground
                    }
                    .frame(maxWidth: .infinity, minHeight: 300, maxHeight: 300)
                    .clipped()

                    VStack(alignment: .leading, spacing: 12) {
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("\(product.price) ₽")
                                    .font(DSTypography.title)

                                HStack(spacing: 4) {
                                    Text(product.name)
                                        .font(DSTypography.body)
                                    Text("\(Int(product.weight))г")
                                        .font(DSTypography.body)
                                        .foregroundColor(DSColors.secondaryText)
                                }
                            }

                            Spacer()

                            Image(systemName: product.isFavorite ? "heart.fill" : "heart")
                                .foregroundColor(product.isFavorite ? DSColors.favorite : DSColors.secondaryText)
                                .padding(10)
                                .background(DSColors.secondaryBackground, in: Circle())
                        }

                        HStack(spacing: 4) {
                            ForEach(0..<5) { i in
                                Image(systemName: i < Int(product.rating.rounded()) ? "star.fill" : "star")
                                    .foregroundColor(.yellow)
                                    .font(.system(size: 14))
                            }
                            Text("\(product.reviews.count) отзывов")
                                .font(DSTypography.caption)
                                .foregroundColor(DSColors.secondaryText)
                            Image(systemName: "chevron.right")
                                .font(.system(size: 10))
                                .foregroundColor(DSColors.secondaryText)
                        }

                        Text(product.description)
                            .font(DSTypography.body)
                            .foregroundColor(DSColors.secondaryText)

                        DSButton(title: "В корзину", style: .primary) {
                            Task { await cartService.addItem(id: product.id) }
                        }
                        .padding(.top, 8)
                    }
                    .padding(16)
                }
            } else {
                ProgressView()
                    .padding(.top, 100)
            }
        }
        .overlay(alignment: .topTrailing) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .padding(12)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
            }
            .padding(16)
        }
        .task {
            await productsService.loadProduct(id: productId)
        }
    }
}
