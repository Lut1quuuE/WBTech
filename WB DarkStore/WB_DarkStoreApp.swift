//
//  WB_DarkStoreApp.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 29.06.2026.
//

import SwiftUI

@main
struct WB_DarkStoreApp: App {
    private let client: Client?
    init() {
        let client = try? APIClientFactory.makeClient(token: Self.apiToken)
        self.client = client
        setupServices()
    }

    var body: some Scene {
        WindowGroup {
            if let client {
                ContentView()
                    .environment(\.apiClient, client)
            }
        }
    }

    private func setupServices() {
        let authService = AuthService()
        if let token = KeychainService.loadToken(), !token.isEmpty {
            authService.login(token: token)
        }
        ServiceLocator.shared.register(service: authService)
        ServiceLocator.shared.register(service: Router())
        ServiceLocator.shared.register(service: UserService())

        if let client {
            let cartService = CartService(client: client)
            ServiceLocator.shared.register(service: cartService)
            Task { await cartService.loadCart() }
            ServiceLocator.shared.register(service: FavouritesService(client: client))
        }
    }

    private static var apiToken: String {
        if let saved = KeychainService.loadToken() { return saved }
        let token = Bundle.main.infoDictionary?["API_TOKEN"] as? String ?? ""
        KeychainService.saveToken(token)
        return token
    }
}
