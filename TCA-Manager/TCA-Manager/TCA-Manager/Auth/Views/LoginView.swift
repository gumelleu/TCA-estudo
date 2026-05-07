//
//  LoginView.swift
//  TCA-Manager
//
//  Created by Gustavo Melleu on 06/05/26.
//

import SwiftUI
import ComposableArchitecture



struct LoginView: View {
    @Bindable var store: StoreOf<LoginFeature>
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Text("Manager")
                .font(.largeTitle)
                .bold()
            
            Text("Faca login para continuar")
            
            
            
            VStack(spacing: 12) {
                TextField("Usuario", text: $store.username)
                
                SecureField("Senha", text: $store.password)
            }
            
            
            if let errorMessage = store.errorMessage {
                Text(errorMessage)
                    .foregroundColor(.red)
            }
            Button{
                store.send(.loginButtonTapped)
            } label: {
                if store.isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                } else {
                    Text("Entrar")
                        .frame(maxWidth: .infinity)
                }
            }
            
            Button("Criar Conta") {
                store.send(.createAccountButtonTapped)
            }
            .foregroundStyle(.blue)
            
            .disabled(store.isLoading)
            
            Spacer()
        }
        .padding(.horizontal, 32)
    }
    
}
