//
//  ReviewFormView.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 06.08.2026.
//

import DesignSystem
import SwiftUI

struct ReviewFormView: View {
    @Environment(\.dismiss) private var dismiss

    let productsService: ProductsService
    let productId: String

    @State private var rating: Int = 5
    @State private var content: String = ""
    @State private var isSubmitting = false

    private var canSubmit: Bool {
        !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !isSubmitting
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header

                if let product = productsService.selectedProduct {
                    productCard(for: product)
                }
                ratingSection
                commentSection
                mediaHints
            }
            .padding(16)
        }
        .safeAreaInset(edge: .bottom) {
            submitBar
        }
    }

    private var header: some View {
        HStack {
            Text("Новый отзыв")
                .font(DSTypography.title)

            Spacer()

            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .foregroundColor(DSColors.secondaryText)
                    .padding(12)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
            }
        }
    }

    private func productCard(for product: Product) -> some View {
        HStack(alignment: .top, spacing: 12) {
            DSRemoteImage(url: URL(string: product.image)) {
                DSColors.secondaryBackground
            }
            .frame(width: 84, height: 84)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 4) {
                    Text(product.name)
                        .font(DSTypography.headline)
                    Text("\(Int(product.weight)) г")
                        .font(DSTypography.body)
                        .foregroundColor(DSColors.secondaryText)
                }

                Text(product.description)
                    .font(DSTypography.caption)
                    .foregroundColor(DSColors.secondaryText)
                    .lineLimit(4)
            }
        }
    }

    private var ratingSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Оценка")
                .font(DSTypography.headline)

            DSRatingPicker(rating: $rating, size: 34)
        }
    }

    private var commentSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Комментарий")
                .font(DSTypography.headline)

            ZStack(alignment: .topLeading) {
                if content.isEmpty {
                    Text("Впечатления, пожелания, проблемы")
                        .font(DSTypography.body)
                        .foregroundColor(DSColors.secondaryText)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 14)
                }

                TextEditor(text: $content)
                    .font(DSTypography.body)
                    .scrollContentBackground(.hidden)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
            }
            .frame(height: 120)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(DSColors.secondaryText.opacity(0.25), lineWidth: 1)
            )
        }
    }

    private var mediaHints: some View {
        VStack(spacing: 12) {
            mediaHint(
                icon: "camera",
                text: "5 файлов JPG, PNG, BMP, GIF.\nдо 10 МБ каждый"
            )
            mediaHint(
                icon: "video",
                text: "Видео в формате MOV, MP4.\nдо 300 МБ"
            )
        }
    }

    private func mediaHint(icon: String, text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 22))
                .foregroundColor(DSColors.favorite)
                .frame(width: 56, height: 56)
                .background(DSColors.secondaryBackground)
                .clipShape(RoundedRectangle(cornerRadius: 12))

            Text(text)
                .font(DSTypography.caption)
                .foregroundColor(DSColors.secondaryText)

            Spacer()
        }
    }

    private var submitBar: some View {
        VStack(spacing: 8) {
            Text("Соглашаюсь с правилами публикации")
                .font(DSTypography.caption)
                .foregroundColor(DSColors.secondaryText)
                .frame(maxWidth: .infinity, alignment: .leading)

            DSButton(
                title: isSubmitting ? "Отправка..." : "Оставить отзыв",
                style: .primary,
                isEnabled: canSubmit
            ) {
                submit()
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.regularMaterial)
    }

    private func submit() {
        isSubmitting = true

        Task {
            let success = await productsService.addReview(
                productId: productId,
                rating: rating,
                content: content.trimmingCharacters(in: .whitespacesAndNewlines)
            )
            isSubmitting = false

            if success {
                dismiss()
            }
        }
    }
}
