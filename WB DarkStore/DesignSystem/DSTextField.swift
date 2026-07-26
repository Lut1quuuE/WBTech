//
//  DSTextField.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 13.07.2026.
//

import SwiftUI

struct DSTextField: View {
    let placeholder: String
    @Binding var text: String
    var isDisabled: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(placeholder)
                .font(DSTypography.caption)
                .foregroundColor(DSColors.secondaryText)

            TextField("", text: $text)
                .font(DSTypography.body)
                .foregroundColor(isDisabled ? DSColors.secondaryText : DSColors.text)
                .disabled(isDisabled)

            Divider()
        }
        .padding(.vertical, 4)
    }
}
