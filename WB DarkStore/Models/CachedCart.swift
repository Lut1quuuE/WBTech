//
//  CachedCartItem.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 25.08.2026.
//


import Foundation
import SwiftData

struct CachedCartItem: Codable {
    var id: String
    var image: String
    var name: String
    var weight: Int
    var price: Int
    var quantity: Int
}

@Model
final class CachedCart {
    var deliveryTime: Int = 0
    var orderPrice: Int = 0
    var deliveryPrice: Int = 0
    var totalPrice: Int = 0
    var totalItems: Int = 0
    var items: [CachedCartItem] = []

    init(
        deliveryTime: Int,
        orderPrice: Int,
        deliveryPrice: Int,
        totalPrice: Int,
        totalItems: Int,
        items: [CachedCartItem]
    ) {
        self.deliveryTime = deliveryTime
        self.orderPrice = orderPrice
        self.deliveryPrice = deliveryPrice
        self.totalPrice = totalPrice
        self.totalItems = totalItems
        self.items = items
    }

    convenience init(from cart: Cart) {
        self.init(
            deliveryTime: cart.deliveryTime,
            orderPrice: cart.orderPrice,
            deliveryPrice: cart.deliveryPrice,
            totalPrice: cart.totalPrice,
            totalItems: cart.totalItems,
            items: cart.items.map {
                CachedCartItem(
                    id: $0.id, image: $0.image, name: $0.name,
                    weight: $0.weight, price: $0.price, quantity: $0.quantity
                )
            }
        )
    }
}