//
//  DSStepper.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 19.07.2026.
//

import SwiftUI

public enum DSStepperStyle {
    case accent
    case plain
}

public struct DSStepper: View {
    @Binding var quantity: Int
    let style: DSStepperStyle
    var onRemove: () -> Void = {}

    public init(
        quantity: Binding<Int>,
        style: DSStepperStyle = .accent,
        onRemove: @escaping () -> Void = {}
    ) {
        self._quantity = quantity
        self.style = style
        self.onRemove = onRemove
    }

    public var body: some View {
        HStack(spacing: 16) {
            Button {
                if quantity <= 1 {
                    onRemove()
                } else {
                    quantity -= 1
                }
            } label: {
                Image(systemName: "minus")
                    .foregroundColor(foreground)
            }

            Text("\(quantity)")
                .font(DSTypography.body)
                .frame(minWidth: 20)
                .foregroundColor(foreground)

            Button {
                quantity += 1
            } label: {
                Image(systemName: "plus")
                    .foregroundColor(foreground)
            }
        }
        .padding(.horizontal, DSSpacing.m)
        .padding(.vertical, DSSpacing.s)
        .background(background)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    @ViewBuilder
    private var background: some View {
        switch style {
        case .accent:
            DSColors.primaryGradient
        case .plain:
            DSColors.secondaryBackground
        }
    }

    private var foreground: Color {
        switch style {
        case .accent:
            DSColors.buttonText
        case .plain:
            DSColors.text
        }
    }
}
