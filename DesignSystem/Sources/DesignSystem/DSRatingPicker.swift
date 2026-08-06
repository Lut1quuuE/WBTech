//
//  DSRatingPicker.swift
//  DesignSystem
//
//  Created by Ramazan Nazaev on 06.08.2026.
//

import SwiftUI

public struct DSRatingPicker: View {
    @Binding private var rating: Int
    private let size: CGFloat

    public init(rating: Binding<Int>, size: CGFloat = 30) {
        self._rating = rating
        self.size = size
    }

    public var body: some View {
        HStack(spacing: 10) {
            ForEach(1...5, id: \.self) { star in
                Image(systemName: star <= rating ? "star.fill" : "star")
                    .font(.system(size: size))
                    .foregroundColor(star <= rating ? .yellow : DSColors.secondaryText.opacity(0.4))
                    .onTapGesture {
                        rating = star
                    }
            }
        }
    }
}
