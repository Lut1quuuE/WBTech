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
    private(set) var orders: [Order] = []
    private(set) var isLoadingOrders = false

    var activeOrder: Order? {
        orders.first { $0.status != .completed && $0.status != .canceled }
    }

    @discardableResult
    func createOrder(addressID: String, paymentMethod: String) async -> Bool {
        isCreatingOrder = true
        error = nil
        defer { isCreatingOrder = false }

        do {
            let response = try await client.createOrder(
                body: .json(
                    .init(paymentMethod: paymentMethod, addressID: addressID)
                )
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

    func loadOrders() async {
        isLoadingOrders = true
        error = nil
        defer { isLoadingOrders = false }

        do {
            let response = try await client.getOrders()
            switch response {
            case .ok(let okResponse):
                orders = try okResponse.body.json.map(Order.init(from:))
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
