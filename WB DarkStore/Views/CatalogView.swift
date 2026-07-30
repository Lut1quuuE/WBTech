//
//  CatalogView.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 30.06.2026.
//

import SwiftUI
import DesignSystem

struct CatalogView: View {
    @Environment(\.apiClient) private var client
    @State private var categoriesService: CategoriesService
    private let router: Router = ServiceLocator.shared.resolve()
    
    init(client: Client) {
        _categoriesService = State(initialValue: CategoriesService(client: client))
    }
    
    var body: some View {
        NavigationStack(path: Binding(
            get: { router.path },
            set: { router.path = $0 }
        )) {
            ScrollView {
                LazyVGrid(columns: [
                    GridItem(.flexible(), spacing: 12, alignment: .top),
                    GridItem(.flexible(), spacing: 12, alignment: .top),
                    GridItem(.flexible(), spacing: 12, alignment: .top)
                ], spacing: 14) {
                    ForEach(categoriesService.categories) { category in
                        Button {
                            router.push(.products(category: category))
                        } label: {
                            CategoryCard(category: category)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
            }
            .navigationTitle("Каталог")
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .products(let category):
                    if let client {
                        ProductsView(client: client, category: category)
                    }
                default:
                    EmptyView()
                }
            }
            .task {
                await categoriesService.loadCategories()
            }
            .overlay {
                if categoriesService.isLoading {
                    ProgressView()
                } else if categoriesService.error != nil {
                    DSErrorView {
                        Task { await categoriesService.loadCategories()}
                    }
                }
            }
        }
    }
}
