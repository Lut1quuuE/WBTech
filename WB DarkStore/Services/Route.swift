//
//  Route.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 13.07.2026.
//

import Foundation

enum Route: Hashable {
    case catalog
    case products(category: Category)
    case productDetail(id: String)
    case login
}

