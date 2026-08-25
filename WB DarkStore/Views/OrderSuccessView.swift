//
//  OrderSuccessView.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 24.08.2026.
//

import DesignSystem
import SwiftUI

struct OrderSuccessView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            DSColors.primaryGradient
                .ignoresSafeArea()
            VStack(alignment: .leading, spacing: 5) {
                Spacer()
                Image(systemName: "checkmark")
                    .font(.system(size: 112, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.bottom, 8)
                Text("Заказ\nоформлен")
                    .font(.system(size: 48, weight: .bold))
                    .foregroundColor(.white)
                Text("Товары уже в процессе сборки, \nскоро привезем!")
                    .font(DSTypography.headline)
                    .foregroundColor(.white.opacity(0.85))
            }
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .safeAreaInset(edge: .bottom) {
            Button {
                dismiss()
            } label: {
                Text("Закрыть")
                    .font(DSTypography.headline)
                    .foregroundColor(DSColors.primary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.white)
                    .clipShape(Capsule())
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 8)
        }
    }
}
