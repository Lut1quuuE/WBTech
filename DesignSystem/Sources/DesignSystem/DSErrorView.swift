//
//  DSErrorView.swift
//  DesignSystem
//
//  Created by Ramazan Nazaev on 30.07.2026.
//


import SwiftUI

public struct DSErrorView: View {
    let message: String
    let onRetry: () -> Void

    public init(message: String = "Ой-ой-ой, произошла ошибочка", onRetry: @escaping () -> Void) {
        self.message = message
        self.onRetry = onRetry
    }

    public var body: some View {
        VStack(spacing: 12) {
            Text(message)
                .font(DSTypography.body)
                .foregroundColor(DSColors.secondaryText)
                .multilineTextAlignment(.center)

            Button("Повторить", action: onRetry)
                .font(DSTypography.body)
                .foregroundColor(DSColors.primary)
        }
        .padding(DSSpacing.xl)
    }
}
