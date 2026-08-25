//
//  AlertService.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 25.08.2026.
//


import Foundation
import Observation

@Observable
final class AlertService {
    struct AlertItem: Identifiable {
        let id = UUID()
        let message: String
    }

    private(set) var currentAlert: AlertItem?

    func show(_ message: String) {
        currentAlert = AlertItem(message: message)
    }

    func dismiss() {
        currentAlert = nil
    }
}

extension Error {
    var userMessage: String {
        switch self as? APIError {
        case .unauthorized:
            "Сессия истекла, войдите заново"
        case .notFound:
            "Не найдено"
        case .unexpected:
            "Что-то пошло не так, попробуйте ещё раз"
        case nil:
            "Не удалось выполнить запрос. Проверьте подключение к интернету"
        }
    }
}