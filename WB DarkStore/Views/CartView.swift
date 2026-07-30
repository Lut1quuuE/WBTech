//
//  CartView.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 13.07.2026.
//

import SwiftUI
import DesignSystem

struct CartView: View {
    @State private var cartService: CartService
    private let authService: AuthService = ServiceLocator.shared.resolve()
    private var totalItemsCount: Int {
        cartService.cart?.items.reduce(0) { $0 + $1.quantity } ?? 0
    }
    init(client: Client) {
        _cartService = State(initialValue: CartService(client: client))
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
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
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                                .foregroundColor(DSColors.destructive)
                        }
                    }
                    if let cart = cartService.cart {
                        Text("\(cart.deliveryTime) минут · \(totalItemsCount) товара")
                            .font(DSTypography.body)
                        
                        VStack(alignment: .leading, spacing: 16) {
                            ForEach(cart.items) { item in
                                CartItemRow(
                                    item: item,
                                    onIncrement: {
                                        Task { await cartService.addItem(id: item.id) }
                                    },
                                    onDecrement: {
                                        Task { await cartService.removeItem(id: item.id) }
                                    },
                                    onRemove: {
                                        Task { await cartService.removeItem(id: item.id) }
                                    }
                                )
                            }
                        }
                    } else if cartService.isLoading {
                        ProgressView()
                            .padding(.top, 100)
                    } else {
                        Text("Корзина пуста")
                            .font(DSTypography.body)
                            .foregroundColor(DSColors.secondaryText)
                            .padding(.top, 100)
                    }
                }
                .padding(16)
            }
            .task {
                await cartService.loadCart()
            }
        }
        
    }
}

private struct CartItemRow: View {
    let item: OrderItem
    let onIncrement: () -> Void
    let onDecrement: () -> Void
    let onRemove: () -> Void
    
    @State private var quantity: Int
    
    init(item: OrderItem, onIncrement: @escaping () -> Void, onDecrement: @escaping () -> Void, onRemove: @escaping () -> Void) {
        self.item = item
        self.onIncrement = onIncrement
        self.onDecrement = onDecrement
        self.onRemove = onRemove
        _quantity = State(initialValue: item.quantity)
    }
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            AsyncImage(url: URL(string: item.image)) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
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
                DSStepper(quantity: $quantity, onRemove: onRemove)
                    .onChange(of: quantity) { oldValue, newValue in
                        if newValue > oldValue {
                            onIncrement()
                        } else if newValue < oldValue {
                            onDecrement()
                        }
                    }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
