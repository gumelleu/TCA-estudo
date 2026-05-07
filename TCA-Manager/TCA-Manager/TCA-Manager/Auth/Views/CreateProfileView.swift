//
//  CreateProfileView.swift
//  TCA-Manager
//
//  Created by Gustavo Melleu on 06/05/26.
//

import SwiftUI
import ComposableArchitecture



struct CreateProfileView: View {
    @Bindable var store: StoreOf<CreateProfileFeature>
    
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Informacoes") {
                    TextField("Nome completo", text: $store.name)
                    TextField("Usuario", text: $store.username)
                    TextField("Cargo", text: $store.role)
                }
                if let errorMessage = store.errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundColor(.red)
                        
                    }
                }
                
                Section {
                    Button {
                        store.send(.createButtonTapped)
                    } label: {
                        if store.isLoading {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                        } else {
                            Text("Criar Perfil")
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .disabled(store.isLoading)
                }
            }
            .navigationTitle(Text("Criar Perfil"))
        }
    }
}
