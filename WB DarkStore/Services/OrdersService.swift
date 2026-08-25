//
//  OrdersService.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 20.08.2026.
//


import Foundation
import Observation

@Observable
final class OrdersService {
    private let client: Client = ServiceLocator.shared.resolve()
    private let alertService: AlertService = ServiceLocator.shared.resolve()
    
    private(set) var isCreatingOrder = false
    private(set) var error: Error?

    @discardableResult
    func createOrder(addressID: String, paymentMethod: String) async -> Bool {
        isCreatingOrder = true
        error = nil
        defer { isCreatingOrder = false }

        do {
            let response = try await client.createOrder(
                body: .json(.init(paymentMethod: paymentMethod, addressID: addressID))
            )
            switch response {
            case .ok:
                return true
            case .badRequest:
                error = APIError.unexpected
            case .unauthorized:
                error = APIError.unauthorized
            case .undocumented:
                error = APIError.unexpected
            }
        } catch {
            self.error = error
        }
        
        if let error {
                alertService.show(error.userMessage)
            }
        return false
    }
}
