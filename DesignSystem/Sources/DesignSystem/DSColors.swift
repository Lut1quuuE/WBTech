//
//  DSColors.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 13.07.2026.
//

import SwiftUI

public struct DSColors {
    public static let primaryGradient = LinearGradient(
        colors: [
            Color(hex: "ED3CCA"),
            Color(hex: "DF34D2"),
            Color(hex: "D02BD9"),
            Color(hex: "BF22E1"),
            Color(hex: "AE1AE8"),
            Color(hex: "9A10F0"),
            Color(hex: "8306F7"),
            Color(hex: "6600FF"),
        ],
        startPoint: .leading,
        endPoint: .trailing
    )

    public static let primary = Color(hex: "7B2FF7")
    public static let favorite = Color(hex: "FF3CAC")
    public static let rating = Color(hex: "FFC107")
    public static let success = Color(hex: "34C759")
    public static let background = Color(.systemBackground)
    public static let secondaryBackground = Color(.secondarySystemBackground)
    public static let text = Color(.label)
    public static let buttonText = Color(.white)
    public static let secondaryText = Color(.secondaryLabel)
    public static let destructive = Color.red

}
