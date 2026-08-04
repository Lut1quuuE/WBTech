//
//  Cart.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 29.06.2026.
//

import Foundation

struct OrderItem: Identifiable, Hashable {
    let id: String
    let image: String
    let name: String
    let weight: Int
    let price: Int
    let quantity: Int

    init(from dto: Components.Schemas.OrderItem) {
        self.id = dto.id
        self.image = dto.image
        self.name = dto.name
        self.weight = dto.weight
        self.price = dto.price
        self.quantity = dto.quantity
    }
}

struct Cart {
    let deliveryTime: Int
    let orderPrice: Int
    let deliveryPrice: Int
    let totalPrice: Int
    let totalItems: Int
    let items: [OrderItem]

    init(
        deliveryTime: Int,
        orderPrice: Int,
        deliveryPrice: Int,
        totalPrice: Int,
        totalItems: Int,
        items: [Components.Schemas.OrderItem]
    ) {
        self.deliveryTime = deliveryTime
        self.orderPrice = orderPrice
        self.deliveryPrice = deliveryPrice
        self.totalPrice = totalPrice
        self.totalItems = totalItems
        self.items = items.map(OrderItem.init(from:)).sorted(by: {
            $0.id < $1.id
        })
    }
}
