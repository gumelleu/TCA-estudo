//
//  Project.swift
//  TCA-Manager
//
//  Created by Gustavo Melleu on 06/05/26.
//

import Foundation

struct Project: Equatable, Identifiable, Codable {
    let id: UUID
    var name: String
    var description: String
    var status: ProjectStatus
    var team: [TeamMember]

    enum ProjectStatus: String, Equatable, Codable, CaseIterable {
        case active = "Ativo"
        case paused = "Pausado"
        case finished = "Finalizado"
    }

    static let mocks: [Project] = [
        Project(
            id: UUID(),
            name: "App iOS",
            description: ".....",
            status: .active,
            team: TeamMember.mocks
        ),
        Project(
            id: UUID(),
            name: "Dashboard Web",
            description: "....",
            status: .paused,
            team: []
        )
    ]
}
