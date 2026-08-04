//
//  CartService.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 19.07.2026.
//

import Foundation
import Observation

@Observable
final class CartService {
    private let client: Client

    private(set) var cart: Cart?
    private(set) var isLoading = false
    private(set) var error: Error?

    init(client: Client) {
        self.client = client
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
                cart = Cart(
                    deliveryTime: body.deliveryTime,
                    orderPrice: body.orderPrice,
                    deliveryPrice: body.deliveryPrice,
                    totalPrice: body.totalPrice,
                    totalItems: body.totalItems,
                    items: body.items
                )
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
        }
    }

    func removeItem(id: String) async {
        do {
            _ = try await client.removeCartItem(path: .init(id: id))
            await loadCart()
        } catch {
            self.error = error
        }
    }
    
    func quantity(for productId: String) -> Int {
        cart?.items.first(where: { $0.id == productId })?.quantity ?? 0
    }
}
