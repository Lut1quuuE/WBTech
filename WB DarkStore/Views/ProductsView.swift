//
//  ProductsView.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 05.07.2026.
//

import SwiftUI
import DesignSystem

struct ProductID: Identifiable {
    let id: String
}

struct ProductsView: View {
    @State private var productsService: ProductsService
    @State private var cartService: CartService
    @State private var selectedProduct: ProductID?
    let category: Category
    let client: Client
    
    init(client: Client, category: Category) {
        self.client = client
        self.category = category
        _productsService = State(initialValue: ProductsService(client: client))
        _cartService = State(initialValue: CartService(client: client))
    }
    
    private let columnsCount = 2
    private let columnSpacing: CGFloat = 12
    private let horizontalPadding: CGFloat = 16
    
    var body: some View {
        GeometryReader { geo in
            let totalSpacing = columnSpacing * CGFloat(columnsCount - 1) + horizontalPadding * 2
            let cardWidth = (geo.size.width - totalSpacing) / CGFloat(columnsCount)
            
            ScrollView {
                LazyVGrid(
                    columns: Array(repeating: GridItem(.fixed(cardWidth), spacing: columnSpacing), count: columnsCount),
                    spacing: 16
                ) {
                    ForEach(productsService.products) { product in
                        ProductCard(product: product, width: cardWidth) {
                            Task { await cartService.addItem(id: product.id) }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedProduct = ProductID(id: product.id)
                        }
                    }
                }
                .padding(.horizontal, horizontalPadding)
            }
        }
        .navigationTitle(category.name)
        .task {
            await productsService.loadProducts(category: category.id)
        }
        .overlay {
            if productsService.isLoading {
                ProgressView()
            } else if productsService.error != nil {
                DSErrorView {
                    Task { await productsService.loadProducts(category: category.id) }
                }
            }        }
        .sheet(item: $selectedProduct) { product in
            ProductDetailView(client: client, productId: product.id)
        }
    }
}
