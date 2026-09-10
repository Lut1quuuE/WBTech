//
//  LoginView.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 13.07.2026.
//

import SwiftUI
import DesignSystem

struct LoginView: View {
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var showError: Bool = false
    
    private let authService: AuthService = ServiceLocator.shared.resolve()
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            header
            Spacer()
            fields
            loginButton
            Spacer()
        }
        .background(DSColors.background)
        .alert("Ошибка", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Введите email и пароль")
        }
    }
    
    private var header: some View {
        VStack(spacing: 8) {
            Text("WB DarkStore")
                .font(DSTypography.title)
                .foregroundColor(DSColors.text)
            
            Text("Войдите чтобы продолжить")
                .font(DSTypography.body)
                .foregroundColor(DSColors.secondaryText)
        }
    }
    
    private var fields: some View {
        VStack(spacing: 16) {
            DSTextField(placeholder: "Email", text: $email)
            DSTextField(placeholder: "Пароль", text: $password)
        }
        .padding(.horizontal, DSSpacing.xl)
    }
    
    private var loginButton: some View {
        DSButton(title: "Войти", style: .primary) {
            guard !email.isEmpty, !password.isEmpty else {
                showError = true
                return
            }
            authService.login(token: Self.apiToken)
        }
        .padding(.horizontal, DSSpacing.xl)
    }
    
    private static var apiToken: String {
        KeychainService.loadToken() ?? ""
    }
}
