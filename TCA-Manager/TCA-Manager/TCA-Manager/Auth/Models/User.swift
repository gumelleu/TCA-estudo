//
//  User.swift
//  TCA-Manager
//
//  Created by Gustavo Melleu on 06/05/26.
//

import Foundation


struct User: Equatable, Identifiable, Codable {
    let id: UUID
    var name: String
    var username: String
    var role: String
    
    
    
    static let mock = User(
        id: UUID(),
        name: "Gustavo Melleu",
        username: "gustavomelleu",
        role: "Administrador"
    )
}
