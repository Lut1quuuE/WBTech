//
//  Category.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 18.07.2026.
//

import Foundation

struct Category: Identifiable, Hashable {
    let id: String
    let name: String
    let image: String

    init(from dto: Components.Schemas.Category) {
        self.id = dto.id
        self.name = dto.name
        self.image = dto.image
    }
}
