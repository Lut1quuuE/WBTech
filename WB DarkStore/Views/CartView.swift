//
//  CartView.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 13.07.2026.
//

import DesignSystem
import SwiftUI

struct CartView: View {
    private let cartService: CartService = ServiceLocator.shared.resolve()
    private let authService: AuthService = ServiceLocator.shared.resolve()
    private var totalItemsCount: Int {
        cartService.cart?.items.reduce(0) { $0 + $1.quantity } ?? 0
    }
    private var itemsPrice: Int {
        cartService.cart?.items.reduce(0) { $0 + $1.price * $1.quantity } ?? 0
    }
    private var deliveryPrice: Int {
        cartService.cart?.deliveryPrice ?? 0
    }
    private var totalPrice: Int {
        itemsPrice + deliveryPrice
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    content
                }
                .padding(16)
            }
            .task {
                await cartService.loadCart()
            }
            .safeAreaInset(edge: .bottom) {
                if totalItemsCount > 0 {
                    checkoutBar
                }
            }
        }

    }

    private var header: some View {
        HStack {
            Text("Корзина")
                .font(DSTypography.title)
            Text("\(totalItemsCount)")
                .font(DSTypography.title)
                .foregroundColor(DSColors.secondaryText)

            Spacer()

            Button {
                authService.logout()
            } label: {
                Image(
                    systemName: "rectangle.portrait.and.arrow.right"
                )
                .foregroundColor(DSColors.destructive)
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        if let cart = cartService.cart, !cart.items.isEmpty {
            subtitle(for: cart)
            itemList(for: cart)
            summary
        } else if cartService.isLoading {
            ProgressView()
                .padding(.top, 100)
        } else {
            Text("Корзина пуста")
                .font(DSTypography.body)
                .foregroundColor(DSColors.secondaryText)
                .padding(.top, 100)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func subtitle(for cart: Cart) -> some View {
        Text(
            "\(cart.deliveryTime) минут · \(totalItemsCount) товара"
        )
        .font(DSTypography.body)
    }

    private func itemList(for cart: Cart) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            ForEach(cart.items) { item in
                CartItemRow(
                    item: item,
                    onIncrement: {
                        Task {
                            await cartService.addItem(
                                id: item.id
                            )
                        }
                    },
                    onDecrement: {
                        Task {
                            await cartService.removeItem(
                                id: item.id
                            )
                        }
                    },
                    onRemove: {
                        Task {
                            await cartService.removeItem(
                                id: item.id
                            )
                        }
                    }
                )
            }
        }
    }

    private var summary: some View {
        VStack(spacing: 10) {
            HStack {
                Text("Товары")
                    .font(DSTypography.body)
                    .foregroundColor(DSColors.secondaryText)
                Spacer()
                Text("\(itemsPrice) ₽")
                    .font(DSTypography.body)
            }

            HStack {
                Text("Доставка")
                    .font(DSTypography.body)
                    .foregroundColor(DSColors.secondaryText)
                Spacer()
                Text(deliveryPrice == 0 ? "Бесплатно" : "\(deliveryPrice) ₽")
                    .font(DSTypography.body)
            }

            Divider()

            HStack {
                Text("Итого")
                    .font(DSTypography.headline)
                Spacer()
                Text("\(totalPrice) ₽")
                    .font(DSTypography.headline)
            }
        }
        .padding(.top, 8)
    }

    private var checkoutBar: some View {
        DSButton(
            title: "Оформить заказ · \(totalPrice) ₽",
            style: .primary,
            isEnabled: totalItemsCount > 0
        ) {
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.regularMaterial)
    }
}

private struct CartItemRow: View {
    let item: OrderItem
    let onIncrement: () -> Void
    let onDecrement: () -> Void
    let onRemove: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            DSRemoteImage(url: URL(string: item.image)) {
                DSColors.secondaryBackground
            }
            .frame(width: 100, height: 100)
            .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 6) {
                Text("\(item.price) ₽")
                    .font(DSTypography.headline)
                HStack {
                    Text("\(item.name)")
                        .font(DSTypography.caption)

                    Text("\(item.weight) г")
                        .font(DSTypography.caption)
                        .foregroundColor(DSColors.secondaryText)
                }
                DSStepper(
                    quantity: Binding(
                        get: { item.quantity },
                        set: { newValue in
                            if newValue > item.quantity {
                                onIncrement()
                            } else if newValue < item.quantity {
                                onDecrement()
                            }
                        }
                    ),
                    style: .plain,
                    onRemove: onRemove
                )
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
