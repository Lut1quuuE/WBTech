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

    var body: some View {
        if let client {
            CatalogView(client: client)
        }
    }
}

#Preview {
    ContentView()
        .environment(\.apiClient, try! APIClientFactory.makeClient(token: ""))
}
