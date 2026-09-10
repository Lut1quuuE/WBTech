//
//  ProductCard.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 02.07.2026.
//

import DesignSystem
import SwiftUI

struct ProductCard: View {
    let product: ProductPreview
    let width: CGFloat
    private let favouritesService: FavouritesService = ServiceLocator.shared.resolve()

    private let cartService: CartService = ServiceLocator.shared.resolve()

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            imageSection
            priceText
            nameText
            ratingRow
            cartControl
        }
        .frame(width: width, alignment: .leading)
    }

    private var imageSection: some View {
        ZStack(alignment: .topTrailing) {
            DSRemoteImage(url: URL(string: product.image)) {
                DSColors.secondaryBackground
            }
            .frame(width: width, height: 256)
            .clipped()
            favoriteIcon
        }
        .frame(width: width, height: 256)
        .clipShape(RoundedRectangle(cornerRadius: DSRadius.large))
    }

    private var favoriteIcon: some View {
        Button {
            Task { await favouritesService.toggle(id: product.id) }
        } label: {
            Image(systemName: favouritesService.isFavourite(product.id) ? "heart.fill" : "heart")
                .foregroundColor(
                    favouritesService.isFavourite(product.id) ? DSColors.favorite : .white
                )
                .symbolEffect(.bounce, value: favouritesService.isFavourite(product.id))
                .padding(DSSpacing.s)
                .background(.ultraThinMaterial, in: Circle())
                .padding(6)
        }
        .buttonStyle(.plain)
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
                .foregroundColor(DSColors.rating)
            Text(String(format: "%.1f", product.rating))
            Image(systemName: "bubble.left.fill")
                .font(.system(size: 10))
            Text("\(product.reviewCount)")
        }
        .font(DSTypography.caption)
        .foregroundColor(DSColors.secondaryText)
    }

    @ViewBuilder
    private var cartControl: some View {
        if cartService.quantity(for: product.id) > 0 {
            DSStepper(
                quantity: Binding(
                    get: { cartService.quantity(for: product.id) },
                    set: { newValue in
                        let current = cartService.quantity(for: product.id)
                        if newValue > current {
                            Task { await cartService.addItem(id: product.id) }
                        } else if newValue < current {
                            Task {
                                await cartService.removeItem(id: product.id)
                            }
                        }
                    }
                ),
                onRemove: {
                    Task { await cartService.removeItem(id: product.id) }
                }
            )
        } else {
            Button {
                Task { await cartService.addItem(id: product.id) }
            } label: {
                Text("В корзину")
                    .font(DSTypography.body)
                    .foregroundColor(DSColors.text)
                    .padding(.horizontal, DSSpacing.m)
                    .padding(.vertical, DSSpacing.s)
                    .background(DSColors.favorite.opacity(0.15))
                    .clipShape(Capsule())
            }
        }
    }
}
