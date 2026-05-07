//
//  TeamMember.swift
//  TCA-Manager
//
//  Created by Gustavo Melleu on 06/05/26.
//

import Foundation

struct TeamMember: Equatable, Identifiable, Codable {
    let id: UUID
    var name: String
    var role: String

    static let mocks: [TeamMember] = [
        TeamMember(id: UUID(), name: "Ana Silva", role: "Designer"),
        TeamMember(id: UUID(), name: "Carlos Souza", role: "Backend"),
        TeamMember(id: UUID(), name: "Maria Lima", role: "iOS Dev")
    ]
}
