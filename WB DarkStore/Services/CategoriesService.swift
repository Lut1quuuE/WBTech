//
//  CategoriesService.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 05.07.2026.
//

import Foundation
import Observation

@Observable
final class CategoriesService {
    private let client: Client

    private(set) var categories: [Category] = []
    private(set) var isLoading = false
    private(set) var error: Error?

    init() {
        self.client = ServiceLocator.shared.resolve()
    }

    func loadCategories() async {
        isLoading = true
        error = nil
        defer { isLoading = false }

        do {
            let response = try await client.getCategories()
            switch response {
            case .ok(let okResponse):
                let dtos = try okResponse.body.json
                categories = dtos.map(Category.init(from:))
            case .unauthorized:
                error = APIError.unauthorized
            case .undocumented:
                error = APIError.unexpected
            }
        } catch {
            self.error = error
        }
    }
}
