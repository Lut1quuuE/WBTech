//
//  LoggingMiddleware.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 01.08.2026.
//


import Foundation
import OpenAPIRuntime
import HTTPTypes

struct LoggingMiddleware: ClientMiddleware {
    func intercept(
        _ request: HTTPTypes.HTTPRequest,
        body: OpenAPIRuntime.HTTPBody?,
        baseURL: URL,
        operationID: String,
        next: @concurrent @Sendable (HTTPTypes.HTTPRequest, OpenAPIRuntime.HTTPBody?, URL) async throws -> (HTTPTypes.HTTPResponse, OpenAPIRuntime.HTTPBody?)
    ) async throws -> (HTTPTypes.HTTPResponse, OpenAPIRuntime.HTTPBody?) {
        print("→ REQUEST [\(operationID)] \(request.method) \(request.path ?? "")")

        var outgoingBody = body
        if let body {
            let bodyData = try await Data(collecting: body, upTo: .max)
            if let bodyString = String(data: bodyData, encoding: .utf8) {
                print("→ REQUEST BODY [\(operationID)]: \(bodyString)")
            }
            outgoingBody = HTTPBody(bodyData)
        }

        let (response, responseBody) = try await next(request, outgoingBody, baseURL)

        print("← RESPONSE [\(operationID)] status: \(response.status.code)")

        guard let responseBody else {
            return (response, responseBody)
        }

        let bodyData = try await Data(collecting: responseBody, upTo: .max)
        if let bodyString = String(data: bodyData, encoding: .utf8) {
            print("← RESPONSE BODY [\(operationID)]: \(bodyString)")
        }

        return (response, HTTPBody(bodyData))
    }
}
