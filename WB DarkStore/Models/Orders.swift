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

enum PaymentMethod: String, CaseIterable, Identifiable {
    case card
    case cash

    var id: String { rawValue }

    var title: String {
        switch self {
        case .card: "Картой"
        case .cash: "Наличными"
        }
    }
}

enum OrderStatus: String, Hashable, CaseIterable {
    case created
    case processing
    case delivering
    case completed
    case canceled

    /// Бэкенд отдаёт только "active"/"completed" — то, что не
    /// совпало ни с одним известным статусом (в т.ч. "active"), считаю "processing"
    init(apiRawValue: String) {
        self = OrderStatus(rawValue: apiRawValue) ?? .processing
    }

    var title: String {
        switch self {
        case .created: "Заказ создан"
        case .processing: "Собираем заказ"
        case .delivering: "В пути"
        case .completed: "Доставлен"
        case .canceled: "Отменён"
        }
    }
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
        self.status = OrderStatus(apiRawValue: dto.status.rawValue)
        self.deliveryDate = dto.deliveryDate
        self.address = Address(from: dto.address)
        self.orderPrice = dto.orderPrice
        self.deliveryPrice = dto.deliveryPrice
        self.totalPrice = dto.totalPrice
        self.totalItems = dto.totalItems
        self.items = dto.items.map(OrderItem.init(from:))
    }
}

struct SavedAddress: Identifiable, Hashable {
    let id: String
    let coordinates: [Double]
    let addressLine: String
    let floor: String?
    let entrance: String?
    let intercomCode: String?
    let comment: String?

    init(from dto: Components.Schemas.AddressWithID) {
        self.id = dto.id
        self.coordinates = dto.coordinates
        self.addressLine = dto.addressLine
        self.floor = dto.floor
        self.entrance = dto.entrance
        self.intercomCode = dto.intercomCode
        self.comment = dto.comment
    }
}

struct AddressDraft {
    var addressLine: String = ""
    var floor: String = ""
    var entrance: String = ""
    var intercomCode: String = ""
    var comment: String = ""

    init() {}

    init(from address: SavedAddress) {
        addressLine = address.addressLine
        floor = address.floor ?? ""
        entrance = address.entrance ?? ""
        intercomCode = address.intercomCode ?? ""
        comment = address.comment ?? ""
    }

    var isValid: Bool {
        !addressLine.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func asInput(coordinates: [Double]) -> Components.Schemas.Address {
        .init(
            coordinates: coordinates,
            addressLine: addressLine,
            floor: floor.isEmpty ? nil : floor,
            entrance: entrance.isEmpty ? nil : entrance,
            intercomCode: intercomCode.isEmpty ? nil : intercomCode,
            comment: comment.isEmpty ? nil : comment
        )
    }
}
