//
//  FavouritesService.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 04.08.2026.
//


import Foundation
import Observation

@Observable
final class FavouritesService {
    private let client: Client
    private let alertService: AlertService = ServiceLocator.shared.resolve()
    
    private(set) var favouriteIds: Set<String> = []
    private(set) var error: Error?

    init(client: Client) {
        self.client = client
    }

    func isFavourite(_ id: String) -> Bool {
        favouriteIds.contains(id)
    }

    func sync(with products: [ProductPreview]) {
        for product in products {
            if product.isFavorite {
                favouriteIds.insert(product.id)
            } else {
                favouriteIds.remove(product.id)
            }
        }
    }

    func sync(with product: Product) {
        if product.isFavorite {
            favouriteIds.insert(product.id)
        } else {
            favouriteIds.remove(product.id)
        }
    }

    func toggle(id: String) async {
        let wasFavourite = isFavourite(id)

        if wasFavourite {
            favouriteIds.remove(id)
        } else {
            favouriteIds.insert(id)
        }

        do {
            if wasFavourite {
                _ = try await client.removeProductFromFavourites(path: .init(id: id))
            } else {
                _ = try await client.addProductToFavourites(path: .init(id: id))
            }
        } catch {
            if wasFavourite {
                favouriteIds.insert(id)
            } else {
                favouriteIds.remove(id)
            }
            self.error = error
            alertService.show(error.userMessage)
        }
    }
}
