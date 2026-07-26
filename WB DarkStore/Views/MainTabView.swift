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
            CatalogView(client: client)
                .tabItem {
                    Label("Каталог", systemImage: "square.grid.2x2")
                }

            CartView(client: client)
                .tabItem {
                    Label("Корзина", systemImage: "cart")
                }
        }
    }
}
