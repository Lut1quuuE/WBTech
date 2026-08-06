//
//  ReviewsView.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 06.08.2026.
//

import DesignSystem
import SwiftUI

struct ReviewsView: View {
    @Environment(\.dismiss) private var dismiss
    let productsService: ProductsService
    let productId: String

    @State private var isFormPresented = false

    var body: some View {
        ScrollView {
            if let product = productsService.selectedProduct {
                VStack(alignment: .leading, spacing: 20) {
                    header(for: product)
                    summary(for: product)
                    writeButton
                    reviewsList(for: product)
                }
                .padding(16)
            }
        }
        .sheet(isPresented: $isFormPresented) {
            ReviewFormView(
                productsService: productsService,
                productId: productId
            )
        }
    }

    private func header(for product: Product) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text("Отзывы")
                .font(DSTypography.title)
            Text("\(product.reviews.count)")
                .font(DSTypography.title)
                .foregroundColor(DSColors.secondaryText)

            Spacer()

            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .padding(12)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
            }
            .padding(12)
        }
    }

    private func summary(for product: Product) -> some View {
        HStack(alignment: .center, spacing: 20) {
            Text(String(format: "%.1f", product.rating))
                .font(.system(size: 64, weight: .regular))

            RatingBreakdown(reviews: product.reviews)
        }
    }

    private var writeButton: some View {
        Button {
            isFormPresented = true
        } label: {
            Text("Написать отзыв")
                .font(DSTypography.headline)
                .foregroundColor(DSColors.text)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(DSColors.favorite.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    @ViewBuilder
    private func reviewsList(for product: Product) -> some View {
        if product.reviews.isEmpty {
            Text("Пока нет отзывов — будьте первым")
                .font(DSTypography.body)
                .foregroundColor(DSColors.secondaryText)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, 40)
        } else {
            VStack(spacing: 12) {
                ForEach(product.reviews) { review in
                    ReviewRow(review: review)
                }
            }
        }
    }
}

private struct RatingBreakdown: View {
    let reviews: [Review]

    private func count(for star: Int) -> Int {
        reviews.filter { $0.rating == star }.count
    }

    private var maxCount: Int {
        max((1...5).map { count(for: $0) }.max() ?? 0, 1)
    }

    var body: some View {
        VStack(spacing: 6) {
            ForEach(Array((1...5).reversed()), id: \.self) { star in
                let value = count(for: star)

                HStack(spacing: 8) {
                    DSRatingStars(
                        rating: Double(star),
                        size: 9,
                        color: value > 0
                            ? .yellow : DSColors.secondaryText.opacity(0.4)
                    )

                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(DSColors.secondaryText.opacity(0.15))
                            Capsule()
                                .fill(DSColors.text)
                                .frame(
                                    width: geo.size.width * CGFloat(value)
                                        / CGFloat(maxCount)
                                )
                        }
                    }
                    .frame(height: 2)

                    Text("\(value)")
                        .font(DSTypography.caption)
                        .foregroundColor(
                            value > 0 ? DSColors.text : DSColors.secondaryText
                        )
                        .frame(minWidth: 20, alignment: .trailing)
                }
            }
        }
    }
}

private struct ReviewRow: View {
    let review: Review

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                DSRatingStars(rating: Double(review.rating), size: 11)

                Text(review.author)
                    .font(DSTypography.headline)

                Text(
                    review.createdAt.formatted(
                        .dateTime.day().month(.abbreviated)
                    )
                )
                .font(DSTypography.caption)
                .foregroundColor(DSColors.secondaryText)

                Spacer()
            }

            Text(review.content)
                .font(DSTypography.body)
                .fixedSize(horizontal: false, vertical: true)

            if !review.images.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(review.images, id: \.self) { imageURL in
                            DSRemoteImage(url: URL(string: imageURL)) {
                                DSColors.background
                            }
                            .frame(width: 72, height: 72)
                            .clipped()
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                    }
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(DSColors.secondaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
