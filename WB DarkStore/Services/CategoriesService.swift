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

    private(set) var categories: [Components.Schemas.Category] = []
    private(set) var isLoading = false
    private(set) var error: Error?

    init(client: Client) {
        self.client = client
    }

    func loadCategories() async {
        isLoading = true
        error = nil
        defer { isLoading = false }

        do {
            let response = try await client.getCategories()
            switch response {
            case .ok(let okResponse):
                categories = try okResponse.body.json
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
