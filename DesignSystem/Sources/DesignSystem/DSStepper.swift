//
//  DSStepper.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 19.07.2026.
//


import SwiftUI

public struct DSStepper: View {
    @Binding var quantity: Int
    var onRemove: () -> Void = {}

    public init(quantity: Binding<Int>, onRemove: @escaping () -> Void = {}) {
            self._quantity = quantity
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
                    .foregroundColor(DSColors.text)
            }

            Text("\(quantity)")
                .font(DSTypography.body)
                .frame(minWidth: 20)

            Button {
                quantity += 1
            } label: {
                Image(systemName: "plus")
                    .foregroundColor(DSColors.text)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(DSColors.secondaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
