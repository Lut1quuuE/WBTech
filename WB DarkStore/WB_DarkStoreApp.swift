//
//  WB_DarkStoreApp.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 29.06.2026.
//

import SwiftData
import SwiftUI

@main
struct WB_DarkStoreApp: App {
    private let client: Client?
    private let modelContainer: ModelContainer

    init() {
        let client = try? APIClientFactory.makeClient(token: Self.apiToken)
        self.client = client
        self.modelContainer = Self.makeModelContainer()
        setupServices()
    }

    var body: some Scene {
        WindowGroup {
            if let client {
                ContentView()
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
        ServiceLocator.shared.register(service: AlertService())

        if let client {
            ServiceLocator.shared.register(service: client)

            let cartService = CartService(
                client: client,
                modelContext: ModelContext(modelContainer)
            )
            ServiceLocator.shared.register(service: cartService)
            Task { await cartService.loadCart() }

            ServiceLocator.shared.register(
                service: FavouritesService(client: client)
            )

            let productsService = ProductsService()
            ServiceLocator.shared.register(service: productsService)

            ServiceLocator.shared.register(service: AddressesService())

            ServiceLocator.shared.register(service: OrdersService())
            ServiceLocator.shared.register(service: UserService())
        }
    }

    private static var apiToken: String {
        if let saved = KeychainService.loadToken() { return saved }
        let token = Bundle.main.infoDictionary?["API_TOKEN"] as? String ?? ""
        KeychainService.saveToken(token)
        return token
    }

    private static func makeModelContainer() -> ModelContainer {
        do {
            return try ModelContainer(for: CachedCart.self)
        } catch {
            fatalError("Не удалось создать ModelContainer: \(error)")
        }
    }
}
