//
//  CartService.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 19.07.2026.
//

import Foundation
import Observation
import SwiftData

@Observable
final class CartService {
    private let store: CartStore
    private let modelContext: ModelContext
    private let alertService: AlertService = ServiceLocator.shared.resolve()

    private(set) var cart: Cart?
    private(set) var isLoading = false
    private(set) var error: Error?

    init(client: Client, modelContext: ModelContext) {
        self.store = CartStore(client: client)
        self.modelContext = modelContext
        self.cart = loadCachedCart()
    }

    func loadCart() async {
        isLoading = true
        error = nil
        defer { isLoading = false }

        do {
            let cart = try await store.loadCart()
            self.cart = cart
            persist(cart)
        } catch {
            self.error = error
        }
    }

    func addItem(id: String) async {
        do {
            try await store.addItem(id: id)
            await loadCart()
        } catch {
            self.error = error
            alertService.show(error.userMessage)
        }
    }

    func removeItem(id: String) async {
        do {
            try await store.removeItem(id: id)
            await loadCart()
        } catch {
            self.error = error
            alertService.show(error.userMessage)
        }
    }

    func quantity(for productId: String) -> Int {
        cart?.items.first(where: { $0.id == productId })?.quantity ?? 0
    }

    // MARK: - Локальный кэш (SwiftData)

    private func loadCachedCart() -> Cart? {
        guard
            let cached = try? modelContext.fetch(FetchDescriptor<CachedCart>())
                .first
        else {
            return nil
        }
        return Cart(from: cached)
    }

    private func persist(_ cart: Cart) {
        let existing =
            (try? modelContext.fetch(FetchDescriptor<CachedCart>())) ?? []
        existing.forEach { modelContext.delete($0) }
        modelContext.insert(CachedCart(from: cart))
        try? modelContext.save()
    }
}
