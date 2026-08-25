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
        var middlewares: [any ClientMiddleware] = [AuthMiddleware(token: token)]

        #if DEBUG
            middlewares.append(LoggingMiddleware())
        #endif

        return try Client(
            serverURL: Servers.server1(),
            configuration: .init(
                dateTranscoder: FlexibleISO8601DateTranscoder()
            ),
            transport: URLSessionTransport(),
            middlewares: middlewares
        )
    }
}
