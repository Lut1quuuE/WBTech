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
    private let client: Client
    private let modelContext: ModelContext
    private let alertService: AlertService = ServiceLocator.shared.resolve()
    
    private(set) var cart: Cart?
    private(set) var isLoading = false
    private(set) var error: Error?

    init(client: Client, modelContext: ModelContext) {
        self.client = client
        self.modelContext = modelContext
        self.cart = loadCachedCart()
    }
    
    func loadCart() async {
        isLoading = true
        error = nil
        defer { isLoading = false }

        do {
            let response = try await client.getCart()
            switch response {
            case .ok(let okResponse):
                let body = try okResponse.body.json
                let newCart = Cart(
                    deliveryTime: body.deliveryTime,
                    orderPrice: body.orderPrice,
                    deliveryPrice: body.deliveryPrice,
                    totalPrice: body.totalPrice,
                    totalItems: body.totalItems,
                    items: body.items
                )
                cart = newCart
                persist(newCart)
            case .unauthorized:
                error = APIError.unauthorized
            case .undocumented:
                error = APIError.unexpected
            }
        } catch {
            self.error = error
        }
    }

    func addItem(id: String) async {
        do {
            _ = try await client.addCartItem(query: .init(id: id))
            await loadCart()
        } catch {
            self.error = error
            alertService.show(error.userMessage)
        }
    }

    func removeItem(id: String) async {
        do {
            _ = try await client.removeCartItem(path: .init(id: id))
            await loadCart()
        } catch {
            self.error = error
            alertService.show(error.userMessage)
        }
    }
    
    func quantity(for productId: String) -> Int {
        cart?.items.first(where: { $0.id == productId })?.quantity ?? 0
    }
    
    private func loadCachedCart() -> Cart? {
        guard let cached = try? modelContext.fetch(FetchDescriptor<CachedCart>()).first else {
            return nil
        }
        return Cart(from: cached)
    }
    
    private func persist(_ cart: Cart) {
            let existing = (try? modelContext.fetch(FetchDescriptor<CachedCart>())) ?? []
            existing.forEach { modelContext.delete($0) }
            modelContext.insert(CachedCart(from: cart))
            try? modelContext.save()
        }
}
