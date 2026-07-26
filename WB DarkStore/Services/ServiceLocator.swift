//
//  ServiceLocator.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 13.07.2026.
//

import Foundation

final class ServiceLocator {
    static let shared = ServiceLocator()

    private var services: [String: Any] = [:]

    private init() {}

    func register<T>(service: T) {
        let key = String(describing: T.self)
        services[key] = service
    }

    func resolve<T>() -> T {
        let key = String(describing: T.self)
        guard let service = services[key] as? T else {
            fatalError("\(key) не зарегистрирован в ServiceLocator")
        }
        return service
    }
}
