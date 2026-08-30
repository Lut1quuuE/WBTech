//
//  CartStore.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 30.08.2026.
//

import Foundation

actor CartStore {
    private let client: Client

    init(client: Client) {
        self.client = client
    }

    func loadCart() async throws -> Cart {
        let response = try await client.getCart()
        switch response {
        case .ok(let okResponse):
            let body = try okResponse.body.json
            return Cart(
                deliveryTime: body.deliveryTime,
                orderPrice: body.orderPrice,
                deliveryPrice: body.deliveryPrice,
                totalPrice: body.totalPrice,
                totalItems: body.totalItems,
                items: body.items
            )
        case .unauthorized:
            throw APIError.unauthorized
        case .undocumented:
            throw APIError.unexpected
        }
    }

    func addItem(id: String) async throws {
        _ = try await client.addCartItem(query: .init(id: id))
    }

    func removeItem(id: String) async throws {
        _ = try await client.removeCartItem(path: .init(id: id))
    }
}
