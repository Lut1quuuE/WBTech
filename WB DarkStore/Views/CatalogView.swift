//
//  CatalogView.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 30.06.2026.
//

import DesignSystem
import SwiftUI

struct CatalogView: View {
    @Environment(\.apiClient) private var client
    @State private var categoriesService: CategoriesService
    private let router: Router = ServiceLocator.shared.resolve()

    init(client: Client) {
        _categoriesService = State(
            initialValue: CategoriesService(client: client)
        )
    }

    var body: some View {
        NavigationStack(
            path: Binding(
                get: { router.path },
                set: { router.path = $0 }
            )
        ) {
            categoriesGrid
                .navigationTitle("Каталог")
                .navigationDestination(for: Route.self) { route in
                    destination(route: route)
                }
                .task {
                    await categoriesService.loadCategories()
                }
                .overlay {
                    overlayContent
                }
        }
    }
    
    private var categoriesGrid: some View {
        ScrollView {
            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 12, alignment: .top),
                    GridItem(.flexible(), spacing: 12, alignment: .top),
                    GridItem(.flexible(), spacing: 12, alignment: .top),
                ],
                spacing: 14
            ) {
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
    }

    @ViewBuilder
    private func destination(route: Route) -> some View {
        switch route {
        case .products(let category):
            if let client {
                ProductsView(client: client, category: category)
            }
        default:
            EmptyView()
        }
    }

    @ViewBuilder
    private var overlayContent: some View {
            if categoriesService.isLoading && categoriesService.categories.isEmpty {
                ProgressView()
            } else if categoriesService.error != nil && categoriesService.categories.isEmpty {
                DSErrorView {
                    Task { await categoriesService.loadCategories() }
                }
            }
        }
}
