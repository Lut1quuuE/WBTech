//
//  Products.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 29.06.2026.
//

import Foundation

struct ProductPreview: Identifiable, Hashable {
    let id: String
    let image: String
    let name: String
    let weight: Double
    let price: Int
    let rating: Double
    let reviewCount: Int
    let isFavorite: Bool
    let discount: Double?

    init(from dto: Components.Schemas.ProductPreview) {
        self.id = dto.id
        self.image = dto.image
        self.name = dto.name
        self.weight = dto.weight
        self.price = dto.price
        self.rating = dto.rating
        self.reviewCount = dto.reviewCount
        self.isFavorite = dto.isFavorite
        self.discount = dto.discount
    }
}

struct Review: Identifiable, Hashable {
    let id = UUID()
    let rating: Int
    let author: String
    let createdAt: Date
    let content: String
    let images: [String]

    init(from dto: Components.Schemas.Review) {
        self.rating = dto.rating
        self.author = dto.author
        self.createdAt = dto.createdAt
        self.content = dto.content
        self.images = dto.images
    }
}

struct Product: Identifiable, Hashable {
    let id: String
    let image: String
    let name: String
    let weight: Double
    let price: Int
    let rating: Double
    let description: String
    let isFavorite: Bool
    let discount: Double?
    let reviews: [Review]

    init(from dto: Components.Schemas.Product) {
        self.id = dto.id
        self.image = dto.image
        self.name = dto.name
        self.weight = dto.weight
        self.price = dto.price
        self.rating = dto.rating
        self.description = dto.description
        self.isFavorite = dto.isFavorite
        self.discount = dto.discount
        self.reviews = (dto.reviews ?? []).map(Review.init(from:))
    }

    static func == (lhs: Product, rhs: Product) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
