//
//  ProductsView.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 05.07.2026.
//

import DesignSystem
import SwiftUI

struct ProductID: Identifiable {
    let id: String
}

struct ProductsView: View {
    @State private var productsService = ProductsService()
    let category: Category

    var body: some View {
        ProductsGridView(
            products: productsService.products
        )
        .navigationTitle(category.name)
        .task {
            await productsService.loadProducts(category: category.id)
        }
        .overlay {
            Group {
                if productsService.isLoading {
                    ProgressView()
                        .transition(.opacity)
                } else if productsService.error != nil {
                    DSErrorView {
                        Task {
                            await productsService.loadProducts(
                                category: category.id
                            )
                        }
                    }
                    .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.25), value: productsService.isLoading)
            .animation(.easeInOut(duration: 0.25), value: productsService.error != nil)
        }
    }
}
