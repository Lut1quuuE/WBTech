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

    private(set) var products: [ProductPreview] = []
    private(set) var isLoading = false
    private(set) var error: Error?

    
    private(set) var selectedProduct: Product?
    private(set) var isLoadingProduct = false
    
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
                let dtos = try okResponse.body.json.data
                products = dtos.map(ProductPreview.init(from:))
            case .unauthorized(_):
                error = APIError.unauthorized
            case .undocumented:
                error = APIError.unexpected
            }
        } catch {
            self.error = error
        }
    }
    func loadProduct(id: String) async {
            isLoadingProduct = true
            error = nil
            defer { isLoadingProduct = false }

            do {
                let response = try await client.getProductById(path: .init(id: id))
                switch response {
                case .ok(let okResponse):
                    let dto = try okResponse.body.json
                    selectedProduct = Product(from: dto)
                case .unauthorized:
                    error = APIError.unauthorized
                case .notFound:
                    error = APIError.unexpected
                case .undocumented:
                    error = APIError.unexpected
                }
            } catch {
                self.error = error
            }
        }
}
