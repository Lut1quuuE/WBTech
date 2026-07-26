//
//  DSButton.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 13.07.2026.
//

import SwiftUI

enum DSButtonStyle {
    case primary
    case secondary
    case outline
    case destructive
}

struct DSButton: View {
    let title: String
    let style: DSButtonStyle
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(DSTypography.headline)
                .foregroundColor(textColor)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(background)
                .cornerRadius(12)
        }
    }

    @ViewBuilder
    private var background: some View {
        switch style {
        case .primary:
            DSColors.primaryGradient
        case .secondary:
            DSColors.primary
        case .outline:
            Color.clear
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(DSColors.secondaryText, lineWidth: 1)
                )
        case .destructive:
            DSColors.destructive
        }
    }

    private var textColor: Color {
        switch style {
        case .primary, .secondary, .destructive:
            return .white
        case .outline:
            return DSColors.text
        }
    }
}
