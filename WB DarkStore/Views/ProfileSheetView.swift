//
//  ProfileSheetView.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 30.08.2026.
//


import DesignSystem
import SwiftUI

struct ProfileSheetView: View {
    @Environment(\.dismiss) private var dismiss
    private let userService: UserService = ServiceLocator.shared.resolve()
    private let ordersService: OrdersService = ServiceLocator.shared.resolve()
    private let cartService: CartService = ServiceLocator.shared.resolve()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    if let activeOrder = ordersService.activeOrder {
                        activeOrderCard(activeOrder)
                    }
                    historySection
                }
                .padding(DSSpacing.l)
            }
            .task { await ordersService.loadOrders() }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundColor(DSColors.secondaryText)
                    }
                }
            }
        }
    }

    private var header: some View {
        NavigationLink {
            ProfileEditView()
        } label: {
            HStack(spacing: 12) {
                Text(avatarLetter)
                    .font(DSTypography.title)
                    .foregroundColor(DSColors.text)
                    .frame(width: 56, height: 56)
                    .background(DSColors.secondaryBackground)
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 4) {
                    Text(userService.profile?.name ?? "")
                        .font(DSTypography.headline)
                        .foregroundColor(DSColors.text)
                    Text(userService.profile?.phone ?? "")
                        .font(DSTypography.body)
                        .foregroundColor(DSColors.secondaryText)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundColor(DSColors.secondaryText)
            }
        }
        .buttonStyle(.plain)
    }

    private var avatarLetter: String {
        userService.profile?.name.first.map { String($0).uppercased() } ?? "?"
    }

    private func activeOrderCard(_ order: Order) -> some View {
        NavigationLink {
            OrderDetailView(order: order)
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(etaText)
                        .font(DSTypography.headline)
                        .foregroundColor(DSColors.text)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12))
                        .foregroundColor(DSColors.secondaryText)
                }
                Text(order.address.addressLine)
                    .font(DSTypography.caption)
                    .foregroundColor(DSColors.secondaryText)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(order.items) { item in
                            DSRemoteImage(url: URL(string: item.image)) {
                                DSColors.secondaryBackground
                            }
                            .frame(width: 96, height: 96)
                            .clipShape(RoundedRectangle(cornerRadius: DSRadius.medium))
                        }
                    }
                }
            }
            .padding(DSSpacing.m)
            .background(DSColors.primary.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }

    private var etaText: String {
        if let deliveryTime = cartService.cart?.deliveryTime {
            "Доставим через \(deliveryTime) минут"
        } else {
            "Заказ в пути"
        }
    }

    @ViewBuilder
    private var historySection: some View {
        Text("История заказов")
            .font(DSTypography.title)

        if ordersService.isLoadingOrders && ordersService.orders.isEmpty {
            ProgressView()
                .frame(maxWidth: .infinity)
        } else if ordersService.error != nil && ordersService.orders.isEmpty {
            DSErrorView {
                Task { await ordersService.loadOrders() }
            }
        } else {
            let pastOrders = ordersService.orders.filter {
                $0.status == .completed || $0.status == .canceled
            }
            if pastOrders.isEmpty {
                Text("Пока нет завершённых заказов")
                    .font(DSTypography.body)
                    .foregroundColor(DSColors.secondaryText)
            } else {
                VStack(spacing: 12) {
                    ForEach(pastOrders) { order in
                        NavigationLink {
                            OrderDetailView(order: order)
                        } label: {
                            OrderHistoryRow(order: order)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}

private struct OrderHistoryRow: View {
    let order: Order

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("\(order.totalPrice) ₽")
                    .font(DSTypography.headline)
                Text("\(order.totalItems) товаров")
                    .font(DSTypography.headline)
                    .foregroundColor(DSColors.secondaryText)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundColor(DSColors.secondaryText)
            }

            if let deliveryDate = order.deliveryDate {
                Text("Доставили \(deliveryDate)")
                    .font(DSTypography.caption)
                    .foregroundColor(DSColors.secondaryText)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(order.items.prefix(6)) { item in
                        DSRemoteImage(url: URL(string: item.image)) {
                            DSColors.secondaryBackground
                        }
                        .frame(width: 44, height: 44)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    if order.items.count > 6 {
                        Text("+\(order.items.count - 6)")
                            .font(DSTypography.caption)
                            .foregroundColor(DSColors.secondaryText)
                            .frame(width: 44, height: 44)
                            .background(DSColors.secondaryBackground)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
        }
        .padding(DSSpacing.m)
        .background(DSColors.secondaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: DSRadius.medium))
    }
}