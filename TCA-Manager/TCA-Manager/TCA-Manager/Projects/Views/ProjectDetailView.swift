//
//  ProjectDetailView.swift
//  TCA-Manager
//
//  Created by Gustavo Melleu on 07/05/26.
//

import Foundation
import SwiftUI
import ComposableArchitecture

struct ProjectDetailView: View {
    @Bindable var store: StoreOf<ProjectDetailFeature>

    var body: some View {
        NavigationStack {
            List {
                Section("Informações") {
                    LabeledContent("Nome", value: store.project.name)
                    LabeledContent("Status", value: store.project.status.rawValue)
                    LabeledContent("Descrição", value: store.project.description)
                }

                Section("Time") {
                    ForEach(store.project.team) { member in
                        VStack(alignment: .leading) {
                            Text(member.name)
                                .font(.headline)
                            Text(member.role)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .onDelete { indexSet in
                        store.send(.deleteMember(indexSet))
                    }

                    Button {
                        store.send(.addMemberTapped)
                    } label: {
                        Label("Adicionar Membro", systemImage: "person.badge.plus")
                    }
                }
            }
            .navigationTitle(store.project.name)
        }
    }
}
