//
//  APIClientKey.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 05.07.2026.
//

import OpenAPIRuntime
import SwiftUI

private struct APIClientKey: EnvironmentKey {
    static let defaultValue: Client? = nil
}

extension EnvironmentValues {
    var apiClient: Client? {
        get { self[APIClientKey.self] }
        set { self[APIClientKey.self] = newValue }
    }
}
