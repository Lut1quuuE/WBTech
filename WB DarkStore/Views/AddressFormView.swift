//
//  AddressFormView.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 18.08.2026.
//


import DesignSystem
import SwiftUI

struct AddressFormView: View {
    enum Mode {
        case create
        case edit(SavedAddress)
    }

    @Environment(\.dismiss) private var dismiss
    private var addressesService: AddressesService = ServiceLocator.shared.resolve()

    let mode: Mode
    @State private var draft: AddressDraft
    @State private var isSaving = false
    @State private var isDeleting = false

    init(mode: Mode) {
        self.mode = mode
        switch mode {
        case .create:
            _draft = State(initialValue: AddressDraft())
        case .edit(let address):
            _draft = State(initialValue: AddressDraft(from: address))
        }
    }

    var body: some View {
        ScrollView {
            adressFields
            .padding(DSSpacing.l)
            .padding(.top, 44)
        }
        .overlay(alignment: .top) {
            header
        }
        .safeAreaInset(edge: .bottom) {
            saveButton
        }
    }
    
    private var adressFields: some View {
        VStack(alignment: .leading, spacing: 4) {
            DSTextField(placeholder: "Адрес", text: $draft.addressLine)
            DSTextField(placeholder: "Подъезд", text: $draft.entrance)
            DSTextField(placeholder: "Этаж", text: $draft.floor)
            DSTextField(placeholder: "Код домофона", text: $draft.intercomCode)
            DSTextField(placeholder: "Комментарий", text: $draft.comment)
        }
    }
    
    private var header: some View {
        HStack {
            DSIconButton(systemImage: "chevron.left") {
                        dismiss()
                    }

            Spacer()

            if case .edit(let address) = mode {
                        DSIconButton(systemImage: "trash", tint: DSColors.destructive) {
                            isDeleting = true
                            Task {
                                if await addressesService.deleteAddress(id: address.id) {
                                    dismiss()
                                }
                                isDeleting = false
                            }
                        }
                        .disabled(isDeleting)
                    }
                }
                .padding(.horizontal, DSSpacing.l)
                .padding(.top, DSSpacing.s)
    }

    private func save() {
        isSaving = true
        Task {
            let success: Bool
            switch mode {
            case .create:
                success = await addressesService.addAddress(draft)
            case .edit(let address):
                success = await addressesService.updateAddress(
                    id: address.id,
                    existingCoordinates: address.coordinates,
                    draft
                )
            }
            isSaving = false
            if success { dismiss() }
        }
    }
    
    private var saveButton: some View {
        DSButton(
            title: isSaving ? "Сохранение..." : "Сохранить",
            style: .primary,
            isEnabled: draft.isValid && !isSaving
        ) {
            save()
        }
        .padding(DSSpacing.l)
    }
}
