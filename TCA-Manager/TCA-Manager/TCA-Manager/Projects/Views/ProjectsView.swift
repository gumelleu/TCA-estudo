//
//  ProjectsView.swift
//  TCA-Manager
//
//  Created by Gustavo Melleu on 07/05/26.
//

import SwiftUI
import ComposableArchitecture

struct ProjectsView: View {
    @Bindable var store: StoreOf<ProjectsFeature>

    var body: some View {
        NavigationStack {
            List {
                ForEach(store.projects) { project in
                    Button {
                        store.send(.projectTapped(project))
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(project.name)
                                .font(.headline)
                                .foregroundStyle(.primary)
                            Text(project.description)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(project.status.rawValue)
                                .font(.caption2)
                                .foregroundStyle(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2)
                                .background(statusColor(project.status))
                                .clipShape(Capsule())
                        }
                        .padding(.vertical, 4)
                    }
                }
                .onDelete { indexSet in
                    store.send(.deleteProject(indexSet))
                }
            }
            .navigationTitle("Projetos")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        store.send(.addProjectTapped)
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .onAppear {
                store.send(.onAppear)
            }
            .sheet(
                item: $store.scope(state: \.projectForm, action: \.projectForm)
            ) { formStore in
                ProjectFormView(store: formStore)
            }
            .sheet(
                item: $store.scope(state: \.projectDetail, action: \.projectDetail)
            ) { detailStore in
                ProjectDetailView(store: detailStore)
            }
        }
    }
    
    func statusColor(_ status: Project.ProjectStatus) -> Color {
        switch status {
        case .active: return .green
        case .paused: return .orange
        case .finished: return .gray
        }
    }
}
