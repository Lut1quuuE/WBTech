//
//  DSButton.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 13.07.2026.
//

import SwiftUI

public enum DSButtonStyle {
    case primary
    case secondary
    case outline
    case destructive
}

public struct DSButton: View {
    let title: String
    let style: DSButtonStyle
    let action: () -> Void
    
    public init(title: String, style: DSButtonStyle, action: @escaping () -> Void) {
            self.title = title
            self.style = style
            self.action = action
        }

    public var body: some View {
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
