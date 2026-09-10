//
//  DSTextField.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 13.07.2026.
//

import SwiftUI

public struct DSTextField: View {
    let placeholder: String
    @Binding var text: String
    var isDisabled: Bool = false
    
    public init(placeholder: String, text: Binding<String>, isDisabled: Bool = false) {
            self.placeholder = placeholder
            self._text = text
            self.isDisabled = isDisabled
        }

    public var body: some View {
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
        .padding(.vertical, DSSpacing.xs)
    }
}
