//
//  UserService.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 13.07.2026.
//

import Foundation
import Observation

struct UserProfile {
    var name: String
    var phone: String
    var birthday: String
    var imageUrl: String?

    init(from dto: Components.Schemas.UserProfile) {
        self.name = dto.name
        self.phone = dto.phone
        self.birthday = dto.birthday
        self.imageUrl = dto.imageUrl
    }
}

@Observable
final class UserService {
    private let client: Client = ServiceLocator.shared.resolve()
    private let alertService: AlertService = ServiceLocator.shared.resolve()

    private(set) var profile: UserProfile?
    private(set) var isLoading = false
    private(set) var error: Error?

    func loadProfile() async {
        isLoading = true
        error = nil
        defer { isLoading = false }

        do {
            let response = try await client.getUserProfile()
            switch response {
            case .ok(let okResponse):
                profile = UserProfile(from: try okResponse.body.json)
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
    func updateProfile(name: String, birthday: String) async -> Bool {
        error = nil
        do {
            let response = try await client.updateUserProfile(
                body: .json(.init(
                    name: name,
                    birthday: birthday,
                    imageUri: profile?.imageUrl ?? ""
                ))
            )
            switch response {
            case .ok:
                await loadProfile()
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
    func deleteAccount() async -> Bool {
        do {
            let response = try await client.deleteUserAccount()
            switch response {
            case .ok:
                return true
            case .unauthorized:
                alertService.show(APIError.unauthorized.userMessage)
            case .undocumented:
                alertService.show(APIError.unexpected.userMessage)
            }
        } catch {
            alertService.show(error.userMessage)
        }
        return false
    }

    func logout() async {
        _ = try? await client.logout()
        // выходим локально независимо от ответа сети — токен всё равно затираем
    }
}
