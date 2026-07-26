//
//  UserService.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 13.07.2026.
//

import Foundation
import Observation

@Observable
final class UserService {
    private(set) var name: String = ""
    private(set) var email: String = ""

    func setUser(name: String, email: String) {
        self.name = name
        self.email = email
    }
}
