//
//  ProductsGridView.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 02.08.2026.
//

import DesignSystem
import SwiftUI

struct ProductsGridView: View {
    let products: [ProductPreview]
    let client: Client

    @State private var selectedProduct: ProductID?

    private let columnsCount = 2
    private let columnSpacing: CGFloat = 12
    private let horizontalPadding: CGFloat = 16

    var body: some View {
        GeometryReader { geo in
            let totalSpacing =
                columnSpacing * CGFloat(columnsCount - 1) + horizontalPadding
                * 2
            let cardWidth =
                (geo.size.width - totalSpacing) / CGFloat(columnsCount)

            ScrollView {
                LazyVGrid(
                    columns: Array(
                        repeating: GridItem(
                            .fixed(cardWidth),
                            spacing: columnSpacing
                        ),
                        count: columnsCount
                    ),
                    spacing: 16
                ) {
                    ForEach(products) { product in
                        ProductCard(
                            product: product,
                            width: cardWidth
                        )
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedProduct = ProductID(id: product.id)
                        }
                    }
                }
                .padding(.horizontal, horizontalPadding)
            }
        }
        .sheet(item: $selectedProduct) { product in
            ProductDetailView(client: client, productId: product.id)
        }
    }
}
