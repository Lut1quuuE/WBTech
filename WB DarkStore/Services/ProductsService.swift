//
//  ProductsService.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 30.06.2026.
//

import Foundation
import Observation
import OpenAPIRuntime

enum APIError: Error {
    case unauthorized
    case unexpected
}

@Observable
final class ProductsService {
    private let client: Client

    private(set) var products: [Components.Schemas.ProductPreview] = []
    private(set) var isLoading = false
    private(set) var error: Error?

    init(client: Client) {
        self.client = client
    }

    func loadProducts(category: String? = nil, page: Int = 1, pageSize: Int = 50) async {
        isLoading = true
        error = nil
        defer { isLoading = false }

        do {
            let response = try await client.getProducts(query: .init(
                category: category, page: page, pageSize: pageSize
            ))
            switch response {
            case .ok(let okResponse):
                products = try okResponse.body.json.data
            case .unauthorized(_):
                error = APIError.unauthorized
            case .undocumented:
                error = APIError.unexpected
            }
        } catch {
            self.error = error
        }
    }
}
