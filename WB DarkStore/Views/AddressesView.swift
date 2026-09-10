//
//  AddressesView.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 18.08.2026.
//


import DesignSystem
import SwiftUI

struct AddressesView: View {
    var onSelect: ((SavedAddress) -> Void)? = nil

    @Environment(\.dismiss) private var dismiss
    
    private var addressesService: AddressesService = ServiceLocator.shared.resolve()
    
    @State private var selectedID: String?
    @State private var editingAddress: SavedAddress?
    @State private var isAddingNew = false

    init(onSelect: ((SavedAddress) -> Void)? = nil) {
            self.onSelect = onSelect
        }
    
    private var selectedAddress: SavedAddress? {
        addressesService.addresses.first {
            $0.id == (selectedID ?? addressesService.selectedAddressID)
        } ?? addressesService.addresses.first
    }

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Мои адреса")
                .navigationBarTitleDisplayMode(.inline)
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
                .task {
                    await addressesService.loadAddresses()
                }
                .sheet(isPresented: $isAddingNew) {
                    AddressFormView(mode: .create)
                }
                .sheet(item: $editingAddress) { address in
                    AddressFormView(mode: .edit(address))
                }
        }
    }

    @ViewBuilder
    private var content: some View {
        Group {
        if addressesService.isLoading && addressesService.addresses.isEmpty {
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .transition(.opacity)
        } else if addressesService.error != nil && addressesService.addresses.isEmpty {
            DSErrorView {
                Task { await addressesService.loadAddresses() }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .transition(.opacity)
        } else {
            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 8) {
                        ForEach(addressesService.addresses) { address in
                            row(for: address)
                        }
                        addNewRow
                    }
                    .padding(DSSpacing.l)
                }

                if selectedAddress != nil {
                    DSButton(title: "Привезти сюда", style: .primary) {
                        if let selectedAddress {
                            onSelect?(selectedAddress)
                            dismiss()
                        }
                    }
                    .padding(DSSpacing.l)
                }
            }
            .transition(.opacity)
        }
        }
        .animation(.easeInOut(duration: 0.25), value: addressesService.isLoading)
        .animation(.easeInOut(duration: 0.25), value: addressesService.error != nil)
    }

    private func row(for address: SavedAddress) -> some View {
        let isSelected = (selectedID ?? addressesService.selectedAddressID ?? addressesService.addresses.first?.id) == address.id

        return HStack(alignment: .top, spacing: 8) {
            VStack(alignment: .leading, spacing: 4) {
                Text(address.addressLine)
                    .font(DSTypography.headline)
                let details = detailsLine(for: address)
                if !details.isEmpty {
                    Text(details)
                        .font(DSTypography.caption)
                        .foregroundColor(DSColors.secondaryText)
                }
            }
            Spacer()
            Button {
                editingAddress = address
            } label: {
                Image(systemName: "pencil")
                    .foregroundColor(DSColors.secondaryText)
            }
        }
        .padding(DSSpacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(isSelected ? DSColors.primary.opacity(0.1) : Color.clear)
        .clipShape(RoundedRectangle(cornerRadius: DSRadius.medium))
        .contentShape(Rectangle())
        .onTapGesture {
            selectedID = address.id
        }
    }

    private func detailsLine(for address: SavedAddress) -> String {
        var parts: [String] = []
        if let floor = address.floor, !floor.isEmpty {
            parts.append("\(floor) этаж")
        }
        if let entrance = address.entrance, !entrance.isEmpty {
            parts.append("\(entrance) подъезд")
        }
        if let intercomCode = address.intercomCode, !intercomCode.isEmpty {
            parts.append("код домофона \(intercomCode)")
        }
        if let comment = address.comment, !comment.isEmpty {
            parts.append(comment)
        }
        return parts.joined(separator: ", ")
    }

    private var addNewRow: some View {
        Button {
            isAddingNew = true
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "plus")
                Text("Новый адрес")
            }
            .font(DSTypography.body)
            .foregroundColor(DSColors.text)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, DSSpacing.xs)
    }
}
