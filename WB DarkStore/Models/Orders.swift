//
//  Orders.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 29.06.2026.
//

import Foundation

struct Address: Hashable {
    let coordinates: [Double]
    let addressLine: String
    let floor: String?
    let entrance: String?
    let intercomCode: String?
    let comment: String?

    init(from dto: Components.Schemas.Address) {
        self.coordinates = dto.coordinates
        self.addressLine = dto.addressLine
        self.floor = dto.floor
        self.entrance = dto.entrance
        self.intercomCode = dto.intercomCode
        self.comment = dto.comment
    }
}

enum OrderStatus: String, Hashable {
    case active
    case completed
}

struct Order: Identifiable, Hashable {
    let id: String
    let status: OrderStatus
    let deliveryDate: String?
    let address: Address
    let orderPrice: Int
    let deliveryPrice: Int
    let totalPrice: Int
    let totalItems: Int
    let items: [OrderItem]

    init(from dto: Components.Schemas.Order) {
        self.id = dto.id
        self.status = OrderStatus(rawValue: dto.status.rawValue) ?? .active
        self.deliveryDate = dto.deliveryDate
        self.address = Address(from: dto.address)
        self.orderPrice = dto.orderPrice
        self.deliveryPrice = dto.deliveryPrice
        self.totalPrice = dto.totalPrice
        self.totalItems = dto.totalItems
        self.items = dto.items.map(OrderItem.init(from:))
    }
}
