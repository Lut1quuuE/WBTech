//
//  AddressesService.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 18.08.2026.
//

import CoreLocation
import Foundation
import Observation

@Observable
final class AddressesService {
    private let client: Client = ServiceLocator.shared.resolve()
    private let alertService: AlertService = ServiceLocator.shared.resolve()

    private(set) var addresses: [SavedAddress] = []
    private(set) var isLoading = false
    private(set) var error: Error?
    private(set) var selectedAddressID: String?
    
    var currentAddress: SavedAddress? {
        addresses.first { $0.id == selectedAddressID } ?? addresses.first
    }

    func selectAddress(_ address: SavedAddress) {
        selectedAddressID = address.id
    }
    
    func loadAddresses() async {
        isLoading = true
        error = nil
        defer { isLoading = false }

        do {
            let response = try await client.getAddresses()
            switch response {
            case .ok(let okResponse):
                let dtos = try okResponse.body.json
                addresses = dtos.map(SavedAddress.init(from:))
            case .unauthorized:
                error = APIError.unauthorized
            case .undocumented:
                error = APIError.unexpected
            }
        } catch {
            self.error = error
        }
    }

    @discardableResult
    func addAddress(_ draft: AddressDraft) async -> Bool {
        error = nil
        let coordinates = await geocodedCoordinates(
            for: draft.addressLine,
            fallback: [0, 0]
        )

        do {
            let response = try await client.createAddress(
                body: .json(draft.asInput(coordinates: coordinates))
            )
            switch response {
            case .ok:
                await loadAddresses()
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

    @discardableResult
    func updateAddress(id: String, existingCoordinates: [Double], _ draft: AddressDraft) async -> Bool {
        error = nil
        let coordinates = await geocodedCoordinates(
            for: draft.addressLine,
            fallback: existingCoordinates
        )

        do {
            let response = try await client.updateAddress(
                path: .init(id: id),
                body: .json(draft.asInput(coordinates: coordinates))
            )
            switch response {
            case .ok:
                await loadAddresses()
                return true
            case .badRequest:
                error = APIError.unexpected
            case .unauthorized:
                error = APIError.unauthorized
            case .notFound:
                error = APIError.notFound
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

    @discardableResult
    func deleteAddress(id: String) async -> Bool {
        error = nil
        let previous = addresses
        addresses.removeAll { $0.id == id }

        do {
            let response = try await client.deleteAddress(path: .init(id: id))
            switch response {
            case .ok:
                return true
            case .unauthorized:
                error = APIError.unauthorized
            case .notFound:
                error = APIError.notFound
            case .undocumented:
                error = APIError.unexpected
            }
        } catch {
            self.error = error
        }
        addresses = previous
        
        if let error {
            alertService.show(error.userMessage)
        }
        return false
    }
    
    private func geocodedCoordinates(for addressLine: String, fallback: [Double]) async -> [Double] {
            do {
                let placemarks = try await CLGeocoder().geocodeAddressString(addressLine)
                if let location = placemarks.first?.location {
                    return [location.coordinate.longitude, location.coordinate.latitude]
                }
            } catch {

            }
            return fallback
        }
}
