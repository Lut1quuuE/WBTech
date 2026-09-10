//
//  DSRatingStars.swift
//  DesignSystem
//
//  Created by Ramazan Nazaev on 06.08.2026.
//

import SwiftUI

public struct DSRatingStars: View {
    private let rating: Double
    private let size: CGFloat
    private let color: Color

    public init(rating: Double, size: CGFloat = 14, color: Color = DSColors.rating) {
        self.rating = rating
        self.size = size
        self.color = color
    }

    public var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<5, id: \.self) { index in
                Image(systemName: index < Int(rating.rounded()) ? "star.fill" : "star")
                    .font(.system(size: size))
                    .foregroundColor(color)
            }
        }
    }
}
