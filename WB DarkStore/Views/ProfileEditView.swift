//
//  ProfileEditView.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 30.08.2026.
//

import DesignSystem
import SwiftUI

struct ProfileEditView: View {
    @Environment(\.dismiss) private var dismiss
    private let userService: UserService = ServiceLocator.shared.resolve()
    private let authService: AuthService = ServiceLocator.shared.resolve()

    @State private var name: String = ""
    @State private var birthday: String = ""
    @State private var isSaving = false
    @State private var isDeleteConfirmationPresented = false

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !isSaving
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 4) {
                avatar

                DSTextField(placeholder: "Имя", text: $name)
                DSTextField(
                    placeholder: "Телефон",
                    text: .constant(userService.profile?.phone ?? ""),
                    isDisabled: true
                )
                DSTextField(placeholder: "День рождения", text: $birthday)

                saveButton
                    .padding(.top, DSSpacing.l)
            }
            .padding(DSSpacing.l)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button("Выйти") {
                        Task {
                            await userService.logout()
                            authService.logout()
                        }
                    }
                    Button("Удалить профиль", role: .destructive) {
                        isDeleteConfirmationPresented = true
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .foregroundColor(DSColors.text)
                }
            }
        }
        .confirmationDialog(
            "Удалить профиль без возможности восстановления?",
            isPresented: $isDeleteConfirmationPresented,
            titleVisibility: .visible
        ) {
            Button("Удалить", role: .destructive) {
                Task {
                    if await userService.deleteAccount() {
                        authService.logout()
                    }
                }
            }
        }
        .task {
            if userService.profile == nil {
                await userService.loadProfile()
            }
            name = userService.profile?.name ?? ""
            birthday = userService.profile?.birthday ?? ""
        }
    }

    private var avatar: some View {
        Text(name.first.map { String($0).uppercased() } ?? "?")
            .font(.system(size: 40, weight: .medium))
            .foregroundColor(DSColors.text)
            .frame(width: 96, height: 96)
            .background(DSColors.secondaryBackground)
            .clipShape(Circle())
            .frame(maxWidth: .infinity)
            .padding(.bottom, DSSpacing.l)
    }

    private var saveButton: some View {
        DSButton(
            title: isSaving ? "Сохранение..." : "Сохранить изменения",
            style: .secondary,
            isEnabled: canSave
        ) {
            save()
        }
    }

    private func save() {
        isSaving = true
        Task {
            let success = await userService.updateProfile(
                name: name,
                birthday: birthday
            )
            isSaving = false
            if success { dismiss() }
        }
    }
}
