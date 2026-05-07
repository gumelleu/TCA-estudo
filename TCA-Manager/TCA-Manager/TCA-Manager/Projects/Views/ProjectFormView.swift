//
//  ProjectFormView.swift
//  TCA-Manager
//
//  Created by Gustavo Melleu on 07/05/26.
//

import Foundation
import SwiftUI
import ComposableArchitecture

struct ProjectFormView: View {
    @Bindable var store: StoreOf<ProjectFormFeature>

    var body: some View {
        NavigationStack {
            Form {
                Section("Informações") {
                    TextField("Nome do projeto", text: $store.name)
                    TextField("Descrição", text: $store.description)
                }

                Section("Status") {
                    Picker("Status", selection: $store.status) {
                        ForEach(Project.ProjectStatus.allCases, id: \.self) { status in
                            Text(status.rawValue).tag(status)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section {
                    Button {
                        store.send(.saveButtonTapped)
                    } label: {
                        Text(store.isEditing ? "Salvar Alterações" : "Criar Projeto")
                            .frame(maxWidth: .infinity)
                    }
                }
            }
            .navigationTitle(store.isEditing ? "Editar Projeto" : "Novo Projeto")
        }
    }
}
