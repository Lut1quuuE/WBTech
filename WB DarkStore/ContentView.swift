//
//  ContentView.swift
//  WB DarkStore
//
//  Created by Ramazan Nazaev on 29.06.2026.
//

import OpenAPIRuntime
import SwiftUI

struct ContentView: View {
    private let authService: AuthService = ServiceLocator.shared.resolve()
    private let alertService: AlertService = ServiceLocator.shared.resolve()

    var body: some View {
        Group {
            if authService.isLoggedIn {
                MainTabView()
            } else {
                LoginView()
            }
        }
        .alert(
            "Ошибка",
            isPresented: Binding(
                get: { alertService.currentAlert != nil },
                set: { isPresented in
                    if !isPresented { alertService.dismiss() }
                }
            ),
            presenting: alertService.currentAlert
        ) { _ in
            Button("ОК", role: .cancel) { alertService.dismiss() }
        } message: { item in
            Text(item.message)
        }
    }
}
