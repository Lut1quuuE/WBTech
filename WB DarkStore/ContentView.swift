//
//  ContentView.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 29.06.2026.
//

import SwiftUI
import OpenAPIRuntime

struct ContentView: View {
    @Environment(\.apiClient) private var client
    private let authService: AuthService = ServiceLocator.shared.resolve()

    var body: some View {
        if authService.isLoggedIn {
            if let client {
                MainTabView(client: client)
            }
        } else {
            LoginView()
        }
    }
}

#Preview {
    ContentView()
        .environment(\.apiClient, try! APIClientFactory.makeClient(token: ""))
}
