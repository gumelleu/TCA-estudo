//
//  CreateProfileFeature.swift
//  TCA-Manager
//
//  Created by Gustavo Melleu on 06/05/26.
//

import Foundation
import ComposableArchitecture


@Reducer
struct CreateProfileFeature {
    
    @ObservableState
    struct State {
        var name: String = ""
        var username: String = ""
        var role: String = ""
        var isLoading: Bool = false
        var errorMessage: String? = nil
    }
    
    enum Action: BindableAction {
        case binding(BindingAction<State>)
        case createButtonTapped
        case delegate(Delegate)
        
        enum Delegate: Equatable {
            case profileCreated(User)
        }
    }
    
    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .binding:
                return .none
                
            case .createButtonTapped:
                guard !state.name.isEmpty, !state.username.isEmpty, !state.role.isEmpty else {
                                  state.errorMessage = "Preencha todos os campos"
                                  return .none
                }
                state.isLoading = true
                state.errorMessage = nil
                return .run { [ name = state.name, username = state.username, role = state.role ] send in
                    try await Task.sleep(for: .seconds(1))
                    let user = User(id: UUID(), name: name, username: username, role: role)
                    await send(.delegate(.profileCreated(user)))
                    
                }
                
            case .delegate:
                return .none
            }
        }
        BindingReducer()
    }
}
