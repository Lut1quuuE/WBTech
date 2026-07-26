//
//  DSColors.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 13.07.2026.
//

import SwiftUI

struct DSColors {
    static let primaryGradient = LinearGradient(
        colors: [
            Color(hex: "ED3CCA"),
            Color(hex: "DF34D2"),
            Color(hex: "D02BD9"),
            Color(hex: "BF22E1"),
            Color(hex: "AE1AE8"),
            Color(hex: "9A10F0"),
            Color(hex: "8306F7"),
            Color(hex: "6600FF")
        ],
        startPoint: .leading,
        endPoint: .trailing
    )

    static let primary = Color(hex: "7B2FF7")

    static let background = Color(.systemBackground)
    static let secondaryBackground = Color(.secondarySystemBackground)

    static let text = Color(.label)
    static let secondaryText = Color(.secondaryLabel)

    static let favorite = Color(hex: "FF3CAC")

    static let destructive = Color.red
}
