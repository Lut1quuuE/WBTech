//
//  AuthMiddleware.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 02.07.2026.
//

import Foundation
import HTTPTypes
import OpenAPIRuntime

struct AuthMiddleware: ClientMiddleware {
    let token: String

    func intercept(
        _ request: HTTPTypes.HTTPRequest,
        body: OpenAPIRuntime.HTTPBody?,
        baseURL: URL,
        operationID: String,
        next:
            @concurrent @Sendable (
                HTTPTypes.HTTPRequest, OpenAPIRuntime.HTTPBody?, URL
            ) async throws -> (HTTPTypes.HTTPResponse, OpenAPIRuntime.HTTPBody?)
    ) async throws -> (HTTPTypes.HTTPResponse, OpenAPIRuntime.HTTPBody?) {
        var request = request
        request.headerFields[.authorization] = "Bearer \(token)"
        return try await next(request, body, baseURL)
    }
}
