//
//  AuthSevice.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 13.07.2026.
//

import Foundation
import Observation

@Observable
final class AuthService {
    private(set) var isLoggedIn: Bool = false
    private(set) var token: String = ""

    func login(token: String) {
        self.token = token
        self.isLoggedIn = true
        KeychainService.saveToken(token)
    }

    func logout() {
        self.token = ""
        self.isLoggedIn = false
    }
}
