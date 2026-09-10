//
//  SearchView.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 04.08.2026.
//


import DesignSystem
import SwiftUI

struct SearchView: View {
    private var productsService: ProductsService = ServiceLocator.shared.resolve()
    @State private var query: String = ""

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
        Group {
            if productsService.isLoading && productsService.products.isEmpty {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .transition(.opacity)
            } else if productsService.error != nil && productsService.products.isEmpty {
                DSErrorView {
                    Task { await productsService.loadProducts(pageSize: 100) }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .transition(.opacity)
            } else if trimmedQuery.isEmpty {
                hint
                    .transition(.opacity)
            } else if results.isEmpty {
                Text("Ничего не найдено")
                    .font(DSTypography.body)
                    .foregroundColor(DSColors.secondaryText)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .transition(.opacity)
            } else {
                ProductsGridView(
                    products: results
                )
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: productsService.isLoading)
        .animation(.easeInOut(duration: 0.25), value: productsService.error != nil)
        .animation(.easeInOut(duration: 0.25), value: trimmedQuery.isEmpty)
        .animation(.easeInOut(duration: 0.25), value: results.isEmpty)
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
