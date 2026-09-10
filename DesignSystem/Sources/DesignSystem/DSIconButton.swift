//
//  DSIconButton.swift
//  DesignSystem
//
//  Created by Ramazan Nazaev on 18.08.2026.
//


import SwiftUI

public struct DSIconButton: View {
    let systemImage: String
    var tint: Color? = nil
    let action: () -> Void

    public init(
        systemImage: String,
        tint: Color? = nil,
        action: @escaping () -> Void
    ) {
        self.systemImage = systemImage
        self.tint = tint
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .foregroundColor(tint)
                .padding(DSSpacing.m)
                .background(.ultraThinMaterial, in: Circle())
        }
    }
}