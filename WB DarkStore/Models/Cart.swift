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

    init(
        id: String,
        image: String,
        name: String,
        weight: Int,
        price: Int,
        quantity: Int
    ) {
        self.id = id
        self.image = image
        self.name = name
        self.weight = weight
        self.price = price
        self.quantity = quantity
    }

    init(from dto: Components.Schemas.OrderItem) {
        self.init(
            id: dto.id,
            image: dto.image,
            name: dto.name,
            weight: dto.weight,
            price: dto.price,
            quantity: dto.quantity
        )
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
        self.items = items.map(OrderItem.init(from:)).sorted { $0.id < $1.id }
    }

    init(
        deliveryTime: Int,
        orderPrice: Int,
        deliveryPrice: Int,
        totalPrice: Int,
        totalItems: Int,
        items: [OrderItem]
    ) {
        self.deliveryTime = deliveryTime
        self.orderPrice = orderPrice
        self.deliveryPrice = deliveryPrice
        self.totalPrice = totalPrice
        self.totalItems = totalItems
        self.items = items.sorted { $0.id < $1.id }
    }

    init(from cached: CachedCart) {
        self.init(
            deliveryTime: cached.deliveryTime,
            orderPrice: cached.orderPrice,
            deliveryPrice: cached.deliveryPrice,
            totalPrice: cached.totalPrice,
            totalItems: cached.totalItems,
            items: cached.items.map {
                OrderItem(
                    id: $0.id,
                    image: $0.image,
                    name: $0.name,
                    weight: $0.weight,
                    price: $0.price,
                    quantity: $0.quantity
                )
            }
        )
    }
}
