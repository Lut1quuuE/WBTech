//
//  FavoriteView.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 01.08.2026.
//

import DesignSystem
import SwiftUI

struct FavoriteView: View {
    private var productsService: ProductsService = ServiceLocator.shared.resolve()
    private let favouritesService: FavouritesService = ServiceLocator.shared.resolve()

    private var favoriteProducts: [ProductPreview] {
        productsService.products.filter { favouritesService.isFavourite($0.id) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            Spacer()
            content
        }
        .task {
            guard productsService.products.isEmpty else { return }
            await productsService.loadProducts(pageSize: 100)
        }
    }

    private var header: some View {
        Text("Избранное")
            .font(DSTypography.title)
            .padding(.horizontal, 16)
            .padding(.top, 16)
    }
    
    @ViewBuilder
    private var content: some View {
        if productsService.isLoading && productsService.products.isEmpty {
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if productsService.error != nil && favoriteProducts.isEmpty {
            DSErrorView {
                Task { await productsService.loadProducts(pageSize: 100) }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if favoriteProducts.isEmpty {
            Text("Пока нет избранных товаров")
                .font(DSTypography.body)
                .foregroundColor(DSColors.secondaryText)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ProductsGridView(products: favoriteProducts)
        }
    }
}
