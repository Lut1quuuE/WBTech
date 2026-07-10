//
//  APIClient.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 29.06.2026.
//

import Foundation
import OpenAPIRuntime
import OpenAPIURLSession

enum APIClientFactory {
    static func makeClient(token: String) throws -> Client {
        try Client(
            serverURL: Servers.server1(),
            transport: URLSessionTransport(),
            middlewares: [AuthMiddleware(token: token)]
        )
    }
}
