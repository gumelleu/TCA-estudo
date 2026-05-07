//
//  ProjectDetailFeature.swift
//  TCA-Manager
//
//  Created by Gustavo Melleu on 07/05/26.
//

import ComposableArchitecture
import Foundation
import SwiftUI

@Reducer
struct ProjectDetailFeature {

    @ObservableState
    struct State {
        var project: Project
    }

    enum Action {
        case addMemberTapped
        case deleteMember(IndexSet)
    }

    var body: some Reducer<State, Action> {
        Reduce/*<State, Action>*/ { state, action in
            switch action {

            case .addMemberTapped:
                let newMember = TeamMember(id: UUID(), name: "Novo Membro", role: "Cargo")
                state.project.team.append(newMember)
                return .none

            case .deleteMember(let indexSet):
                state.project.team.remove(atOffsets: indexSet)
                return .none
            }
        }
    }
}
