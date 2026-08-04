//
//  SearchView.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 04.08.2026.
//


import DesignSystem
import SwiftUI

struct SearchView: View {
    let client: Client
    @State private var productsService: ProductsService
    @State private var query: String = ""

    init(client: Client) {
        self.client = client
        _productsService = State(initialValue: ProductsService(client: client))
    }

    private var trimmedQuery: String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var results: [ProductPreview] {
        guard !trimmedQuery.isEmpty else { return [] }
        return productsService.products.filter {
            $0.name.localizedCaseInsensitiveContains(trimmedQuery)
        }
    }

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Поиск")
                .searchable(text: $query, prompt: "Название товара")
                .searchSuggestions {
                    ForEach(results.prefix(6)) { product in
                        HStack(spacing: 8) {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(DSColors.secondaryText)
                            Text(product.name)
                        }
                        .searchCompletion(product.name)
                    }
                }
                .task {
                    await productsService.loadProducts(pageSize: 100)
                }
        }
    }

    @ViewBuilder
    private var content: some View {
        if productsService.isLoading && productsService.products.isEmpty {
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if productsService.error != nil && productsService.products.isEmpty {
            DSErrorView {
                Task { await productsService.loadProducts(pageSize: 100) }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if trimmedQuery.isEmpty {
            hint
        } else if results.isEmpty {
            Text("Ничего не найдено")
                .font(DSTypography.body)
                .foregroundColor(DSColors.secondaryText)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ProductsGridView(
                products: results,
                client: client
            )
        }
    }

    private var hint: some View {
        VStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 32))
                .foregroundColor(DSColors.secondaryText)
            Text("Введите название товара")
                .font(DSTypography.body)
                .foregroundColor(DSColors.secondaryText)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
