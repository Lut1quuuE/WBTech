//
//  CatalogView.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 30.06.2026.
//

import SwiftUI

struct CatalogView: View {
    @Environment(\.apiClient) private var client
    @State private var categoriesService: CategoriesService

    init(client: Client) {
        _categoriesService = State(initialValue: CategoriesService(client: client))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: [
                    GridItem(.flexible(), alignment: .top),
                    GridItem(.flexible(), alignment: .top),
                    GridItem(.flexible(), alignment: .top)
                ], spacing: 12) {
                    ForEach(categoriesService.categories, id: \.id) { category in
                        NavigationLink(value: category) {
                            CategoryCard(category: category)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
            }
            .navigationTitle("Каталог")
            .navigationDestination(for: Components.Schemas.Category.self) { category in
                if let client {
                    ProductsView(client: client, category: category)
                }
            }
            .task {
                await categoriesService.loadCategories()
            }
            .overlay {
                if categoriesService.isLoading {
                    ProgressView()
                } else if let error = categoriesService.error {
                    Text("Ошибка: \(error.localizedDescription)")
                }
            }
        }
    }
}
