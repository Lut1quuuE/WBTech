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
    case notFound
}

@Observable
final class ProductsService {
    private let client: Client = ServiceLocator.shared.resolve()

    private(set) var products: [ProductPreview] = []
    private(set) var isLoading = false
    private(set) var error: Error?

    private(set) var selectedProduct: Product?
    private(set) var isLoadingProduct = false

    private let favouritesService: FavouritesService = ServiceLocator.shared
        .resolve()
    private let alertService: AlertService = ServiceLocator.shared.resolve()

    func loadProducts(
        category: String? = nil,
        page: Int = 1,
        pageSize: Int = 50
    ) async {
        isLoading = true
        error = nil
        defer { isLoading = false }

        do {
            let response = try await client.getProducts(
                query: .init(
                    category: category,
                    page: page,
                    pageSize: pageSize
                )
            )
            switch response {
            case .ok(let okResponse):
                let dtos = try okResponse.body.json.data
                products = dtos.map(ProductPreview.init(from:))
                favouritesService.sync(with: products)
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
        selectedProduct = nil
        defer { isLoadingProduct = false }

        do {
            let response = try await client.getProductById(path: .init(id: id))
            switch response {
            case .ok(let okResponse):
                let dto = try okResponse.body.json
                selectedProduct = Product(from: dto)
                if let selectedProduct {
                    favouritesService.sync(with: selectedProduct)
                }
            case .unauthorized:
                error = APIError.unauthorized
            case .notFound:
                error = APIError.unexpected
            case .undocumented:
                error = APIError.unexpected
            }
        } catch {
            print("Error type: \(type(of: error))")
            print("Error: \(error)")
            if let clientError = error as? ClientError {
                print("Underlying: \(clientError.underlyingError)")
            }
            self.error = error
        }
    }

    func addReview(productId: String, rating: Int, content: String) async
        -> Bool
    {
        error = nil

        do {
            let response = try await client.addProductReview(
                path: .init(id: productId),
                body: .json(.init(rating: rating, content: content, images: []))
            )

            switch response {
            case .ok:
                await loadProduct(id: productId)
                return true
            case .badRequest:
                let apiError = APIError.unexpected
                error = apiError
                alertService.show(apiError.userMessage)
                return false
            case .unauthorized:
                let apiError = APIError.unauthorized
                error = apiError
                alertService.show(apiError.userMessage)
                return false
            case .notFound:
                let apiError = APIError.notFound
                error = apiError
                alertService.show(apiError.userMessage)
                return false
            case .undocumented:
                let apiError = APIError.unexpected
                error = apiError
                alertService.show(apiError.userMessage)
                return false
            }
        } catch {
            self.error = error
            alertService.show(error.userMessage)
            return false
        }
    }
}
