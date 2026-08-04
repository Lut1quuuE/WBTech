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
    @State private var productsService: ProductsService
    let category: Category
    let client: Client

    init(client: Client, category: Category) {
        self.client = client
        self.category = category
        _productsService = State(initialValue: ProductsService(client: client))
    }

    var body: some View {
        ProductsGridView(
            products: productsService.products,
            client: client
        )
        .navigationTitle(category.name)
        .task {
            await productsService.loadProducts(category: category.id)
        }
        .overlay {
            if productsService.isLoading {
                ProgressView()
            } else if productsService.error != nil {
                DSErrorView {
                    Task {
                        await productsService.loadProducts(
                            category: category.id
                        )
                    }
                }
            }
        }
    }
}
