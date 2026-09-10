//
//  ProductDetailView.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 18.07.2026.
//

import DesignSystem
import SwiftUI

struct ProductDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var areReviewsPresented = false

    let productId: String
    private var productsService: ProductsService = ServiceLocator.shared
        .resolve()
    private let cartService: CartService = ServiceLocator.shared.resolve()
    private let favouritesService: FavouritesService = ServiceLocator.shared
        .resolve()

    init(productId: String) {
        self.productId = productId
    }

    private var currentProduct: Product? {
        guard let product = productsService.selectedProduct,
            product.id == productId
        else {
            return nil
        }
        return product
    }

    var body: some View {
        ScrollView {
            Group {
                if let product = currentProduct {
                    VStack(alignment: .leading, spacing: 0) {
                        image(for: product)
                        detailsSection(for: product)
                    }
                    .transition(.opacity)
                } else if productsService.isLoadingProduct {
                    ProgressView()
                        .padding(.top, 100)
                        .transition(.opacity)
                } else if productsService.error != nil {
                    DSErrorView {
                        Task {
                            await productsService.loadProduct(id: productId)
                        }
                    }
                    .padding(.top, 100)
                    .transition(.opacity)
                }
            }
            .animation(
                .easeInOut(duration: 0.25),
                value: productsService.isLoadingProduct
            )
            .animation(
                .easeInOut(duration: 0.25),
                value: productsService.error != nil
            )
        }
        .overlay(alignment: .topTrailing) {
            closeButton
        }
        .task {
            await productsService.loadProduct(id: productId)
        }
        .sheet(isPresented: $areReviewsPresented) {
            if let product = currentProduct {
                ReviewsView(
                    productsService: productsService,
                    productId: productId
                )
            }
        }
    }

    private func image(for product: Product) -> some View {
        DSRemoteImage(url: URL(string: product.image)) {
            DSColors.secondaryBackground
        }
        .frame(maxWidth: .infinity, minHeight: 300, maxHeight: 300)
        .clipped()
    }

    private func detailsSection(for product: Product) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            header(for: product)
            ratingRow(for: product)

            Text(product.description)
                .font(DSTypography.body)
                .foregroundColor(DSColors.secondaryText)

            cartControl(for: product)
                .padding(.top, DSSpacing.s)
        }
        .padding(DSSpacing.l)
    }

    @ViewBuilder
    private func cartControl(for product: Product) -> some View {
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
            .frame(maxWidth: .infinity, alignment: .center)
        } else {
            DSButton(title: "В корзину", style: .primary) {
                Task { await cartService.addItem(id: product.id) }
            }
        }
    }

    private func header(for product: Product) -> some View {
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
            Button {
                Task { await favouritesService.toggle(id: product.id) }
            } label: {
                Image(
                    systemName: favouritesService.isFavourite(product.id)
                        ? "heart.fill" : "heart"
                )
                .foregroundColor(
                    favouritesService.isFavourite(product.id)
                        ? DSColors.favorite : DSColors.secondaryText
                )
                .symbolEffect(
                    .bounce,
                    value: favouritesService.isFavourite(product.id)
                )
                .padding(10)
                .background(DSColors.secondaryBackground, in: Circle())
            }
            .buttonStyle(.plain)
        }
    }

    private func ratingRow(for product: Product) -> some View {
        Button {
            areReviewsPresented = true
        } label: {
            HStack(spacing: 4) {
                DSRatingStars(rating: product.rating)

                Text("\(product.reviews.count) отзывов")
                    .font(DSTypography.caption)
                    .foregroundColor(DSColors.secondaryText)
                Image(systemName: "chevron.right")
                    .font(.system(size: 10))
                    .foregroundColor(DSColors.secondaryText)
            }
        }
    }

    private var closeButton: some View {
        DSIconButton(systemImage: "xmark") {
            dismiss()
        }
        .padding(DSSpacing.l)
    }
}
