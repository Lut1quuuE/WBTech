//
//  CatalogView.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 30.06.2026.
//

import DesignSystem
import SwiftUI

struct CatalogView: View {
    @State private var categoriesService = CategoriesService()
    private let router: Router = ServiceLocator.shared.resolve()
    private let addressesService: AddressesService = ServiceLocator.shared.resolve()
    private let cartService: CartService = ServiceLocator.shared.resolve()
    private let userService: UserService = ServiceLocator.shared.resolve()
    
    @State private var isAddressPickerPresented = false
    @State private var isProfilePresented = false
    
    var body: some View {
        NavigationStack(
            path: Binding(
                get: { router.path },
                set: { router.path = $0 }
            )
        ) {
            VStack(spacing: 10) {
                topCard
                categoriesGrid
            }
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: Route.self) { route in
                destination(route: route)
            }
            .task { await categoriesService.loadCategories() }
            .task { await addressesService.loadAddresses() }
            .task { await userService.loadProfile() }
            .overlay { overlayContent }
            .sheet(isPresented: $isAddressPickerPresented) {
                AddressesView { address in
                    addressesService.selectAddress(address)
                }
            }
            .sheet(isPresented: $isProfilePresented) {
                ProfileSheetView()
            }
        }
    }
        
        private var topCard: some View {
                HStack(spacing: 12) {
                    Button {
                        isAddressPickerPresented = true
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 4) {
                                Text(addressesService.currentAddress?.addressLine ?? "Выбрать адрес")
                                    .font(DSTypography.headline)
                                    .foregroundColor(DSColors.text)
                                    .lineLimit(1)
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundColor(DSColors.secondaryText)
                            }
                            if let deliveryTime = cartService.cart?.deliveryTime {
                                Text("Доставка от \(deliveryTime) минут")
                                    .font(DSTypography.caption)
                                    .foregroundColor(DSColors.secondaryText)
                            }
                        }
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    Button {
                        isProfilePresented = true
                    } label: {
                        avatarCircle
                    }
                    .buttonStyle(.plain)
                }
                .padding(DSSpacing.m)
                .background(DSColors.secondaryBackground)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal, DSSpacing.l)
                .padding(.top, DSSpacing.s)
            }
    
    private var avatarCircle: some View {
        let letter = userService.profile?.name.first.map { String($0).uppercased() } ?? "?"
        return Text(letter)
            .font(DSTypography.headline)
            .foregroundColor(DSColors.text)
            .frame(width: 40, height: 40)
            .background(DSColors.secondaryBackground)
            .overlay(Circle().stroke(DSColors.secondaryText.opacity(0.2)))
            .clipShape(Circle())
    }
        
    private var categoriesGrid: some View {
        ScrollView {
            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 12, alignment: .top),
                    GridItem(.flexible(), spacing: 12, alignment: .top),
                    GridItem(.flexible(), spacing: 12, alignment: .top),
                ],
                spacing: 14
            ) {
                ForEach(categoriesService.categories) { category in
                    Button {
                        router.push(.products(category: category))
                    } label: {
                        CategoryCard(category: category)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, DSSpacing.l)
        }
    }

    @ViewBuilder
    private func destination(route: Route) -> some View {
        switch route {
        case .products(let category):
                ProductsView(category: category)
        default:
            EmptyView()
        }
    }

    @ViewBuilder
    private var overlayContent: some View {
        Group {
            if categoriesService.isLoading && categoriesService.categories.isEmpty {
                ProgressView()
                    .transition(.opacity)
            } else if categoriesService.error != nil && categoriesService.categories.isEmpty {
                DSErrorView {
                    Task { await categoriesService.loadCategories() }
                }
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: categoriesService.isLoading)
        .animation(.easeInOut(duration: 0.25), value: categoriesService.error != nil)
    }
}
