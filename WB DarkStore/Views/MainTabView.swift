//
//  MainTabView.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 13.07.2026.
//

import SwiftUI

struct MainTabView: View {
    let client: Client

    var body: some View {
        TabView {
            Tab("Каталог", systemImage: "square.grid.2x2") {
                CatalogView(client: client)
            }

            Tab("Корзина", systemImage: "cart") {
                CartView()
            }

            Tab("Избранное", systemImage: "heart") {
                FavoriteView(client: client)
            }

            Tab("Поиск", systemImage: "magnifyingglass", role: .search) {
                SearchView(client: client)
            }
        }
    }
}
