//
//  FlexibleISO8601DateTranscoder.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 01.08.2026.
//

import Foundation
import OpenAPIRuntime

struct FlexibleISO8601DateTranscoder: DateTranscoder {

    // Форматтер без дробных секунд: "2024-02-02T19:20:00Z"
    private let plainFormatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter
    }()

    // Форматтер с дробными секундами (поддерживает до миллисекунд): "2024-02-02T19:20:00.123Z"
    private let fractionalFormatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [
            .withInternetDateTime, .withFractionalSeconds,
        ]
        return formatter
    }()

    func encode(_ date: Date) throws -> String {
        // При отправке на сервер всегда используем обычный формат без дробных секунд
        plainFormatter.string(from: date)
    }

    func decode(_ dateString: String) throws -> Date {
        // Сначала пробуем обычный формат (самый частый случай)
        if let date = plainFormatter.date(from: dateString) {
            return date
        }

        // Если есть дробная часть — нормализуем её до миллисекунд перед парсингом
        if let normalized = normalizeFractionalSeconds(dateString),
            let date = fractionalFormatter.date(from: normalized)
        {
            return date
        }

        throw DecodingError.dataCorrupted(
            DecodingError.Context(
                codingPath: [],
                debugDescription:
                    "Expected date string to be ISO8601-formatted, got: \(dateString)"
            )
        )
    }

    /// Обрезает дробную часть секунд до 3 знаков (миллисекунды),
    /// так как ISO8601DateFormatter не умеет парсить наносекунды (9 знаков)
    private func normalizeFractionalSeconds(_ dateString: String) -> String? {
        // Ищем паттерн ".123456789Z" и обрезаем до ".123Z"
        guard let dotIndex = dateString.firstIndex(of: ".") else {
            return nil
        }

        let beforeDot = dateString[..<dotIndex]
        let afterDot = dateString[dateString.index(after: dotIndex)...]

        // Находим где заканчивается дробная часть (первый нецифровой символ, обычно 'Z' или '+')
        guard let endIndex = afterDot.firstIndex(where: { !$0.isNumber }) else {
            return nil
        }

        let fractionalDigits = afterDot[..<endIndex]
        let suffix = afterDot[endIndex...]  // "Z" или "+03:00" и т.д.

        // Обрезаем или дополняем до 3 знаков
        let truncated = String(fractionalDigits.prefix(3)).padding(
            toLength: 3,
            withPad: "0",
            startingAt: 0
        )

        return "\(beforeDot).\(truncated)\(suffix)"
    }
}
