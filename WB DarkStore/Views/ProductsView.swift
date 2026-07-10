//
//  ProductsView.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 05.07.2026.
//

import SwiftUI

struct ProductsView: View {
    @State private var productsService: ProductsService
    let category: Components.Schemas.Category

    init(client: Client, category: Components.Schemas.Category) {
        self.category = category
        _productsService = State(initialValue: ProductsService(client: client))
    }

    var body: some View {
        ScrollView {
            LazyVGrid(columns: [
                GridItem(.flexible(), alignment: .top),
                GridItem(.flexible(), alignment: .top),
                GridItem(.flexible(), alignment: .top)
            ], spacing: 12) {
                ForEach(productsService.products, id: \.id) { product in
                    ProductCard(product: product)
                }
            }
            .padding(.horizontal, 16)
        }
        .navigationTitle(category.name)
        .task {
            await productsService.loadProducts(category: category.id)
        }
        .overlay {
            if productsService.isLoading {
                ProgressView()
            } else if let error = productsService.error {
                Text("Ошибка: \(error.localizedDescription)")
            }
        }
    }
}
