//
//  OrderDetailView.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 30.08.2026.
//


import DesignSystem
import SwiftUI

struct OrderDetailView: View {
    let order: Order

    private let cartService: CartService = ServiceLocator.shared.resolve()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                statusBadge
                addressSection
                itemsSection
                summarySection
            }
            .padding(DSSpacing.l)
        }
        .navigationTitle("Заказ")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var statusBadge: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(statusColor)
                .frame(width: 10, height: 10)
            Text(order.status.title)
                .font(DSTypography.headline)

            Spacer()

            if let eta {
                Text(eta)
                    .font(DSTypography.caption)
                    .foregroundColor(DSColors.secondaryText)
            }
        }
        .padding(DSSpacing.m)
        .background(DSColors.secondaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: DSRadius.medium))
    }

    private var statusColor: Color {
        switch order.status {
        case .created, .processing: DSColors.secondaryText
        case .delivering: DSColors.primary
        case .completed: DSColors.success
        case .canceled: DSColors.destructive
        }
    }

    private var eta: String? {
        guard order.status != .completed, order.status != .canceled else { return nil }
        guard let deliveryTime = cartService.cart?.deliveryTime else { return nil }
        return "~\(deliveryTime) минут"
    }

    private var addressSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Адрес доставки")
                .font(DSTypography.caption)
                .foregroundColor(DSColors.secondaryText)
            Text(order.address.addressLine)
                .font(DSTypography.body)
            if let deliveryDate = order.deliveryDate {
                Text("Доставлено \(deliveryDate)")
                    .font(DSTypography.caption)
                    .foregroundColor(DSColors.secondaryText)
            }
        }
    }

    private var itemsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Состав заказа")
                .font(DSTypography.headline)

            ForEach(order.items) { item in
                HStack(spacing: 12) {
                    DSRemoteImage(url: URL(string: item.image)) {
                        DSColors.secondaryBackground
                    }
                    .frame(width: 56, height: 56)
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.name)
                            .font(DSTypography.body)
                        Text("\(item.quantity) × \(item.price) ₽")
                            .font(DSTypography.caption)
                            .foregroundColor(DSColors.secondaryText)
                    }

                    Spacer()

                    Text("\(item.price * item.quantity) ₽")
                        .font(DSTypography.body)
                }
            }
        }
    }

    private var summarySection: some View {
        VStack(spacing: 10) {
            HStack {
                Text("Товары")
                    .foregroundColor(DSColors.secondaryText)
                Spacer()
                Text("\(order.orderPrice) ₽")
            }
            HStack {
                Text("Доставка")
                    .foregroundColor(DSColors.secondaryText)
                Spacer()
                Text(order.deliveryPrice == 0 ? "Бесплатно" : "\(order.deliveryPrice) ₽")
            }
            Divider()
            HStack {
                Text("Итого")
                    .font(DSTypography.headline)
                Spacer()
                Text("\(order.totalPrice) ₽")
                    .font(DSTypography.headline)
            }
        }
        .font(DSTypography.body)
    }
}
