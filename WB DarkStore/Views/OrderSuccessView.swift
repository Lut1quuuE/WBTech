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
    @State private var isContentVisible = false

    var body: some View {
        ZStack {
            DSColors.primaryGradient
                .ignoresSafeArea()
            VStack(alignment: .leading, spacing: 5) {
                Spacer()
                Image(systemName: "checkmark")
                    .font(.system(size: 112, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.bottom, DSSpacing.s)
                    .scaleEffect(isContentVisible ? 1 : 0.4)
                    .opacity(isContentVisible ? 1 : 0)
                Text("Заказ\nоформлен")
                    .font(.system(size: 48, weight: .bold))
                    .foregroundColor(.white)
                    .opacity(isContentVisible ? 1 : 0)
                    .offset(y: isContentVisible ? 0 : 12)
                Text("Товары уже в процессе сборки, \nскоро привезем!")
                    .font(DSTypography.headline)
                    .foregroundColor(.white.opacity(0.85))
                    .opacity(isContentVisible ? 1 : 0)
                    .offset(y: isContentVisible ? 0 : 12)
            }
            .padding(DSSpacing.xl)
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
                    .padding(.vertical, DSSpacing.l)
                    .background(Color.white)
                    .clipShape(Capsule())
            }
            .padding(.horizontal, DSSpacing.xl)
            .padding(.bottom, DSSpacing.s)
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                isContentVisible = true
            }
        }
    }
}
