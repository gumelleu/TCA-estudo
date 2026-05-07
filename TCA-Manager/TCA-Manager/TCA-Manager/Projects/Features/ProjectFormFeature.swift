//
//  ProjectFormFeature.swift
//  TCA-Manager
//
//  Created by Gustavo Melleu on 06/05/26.
//


//Formulário de criar e editar projetos


// @Reducer
// Macro principal do TCA. Transforma esta struct numa Feature
// completa, gerando automaticamente as conformances necessárias.
// Todo arquivo de lógica no TCA começa com @Reducer.



// @ObservableState
// Faz com que a View observe o estado automaticamente.
// Quando qualquer propriedade mudar, só a parte da View que usa aquela propriedade será redesenhada — performance otimizada.


// State
// É a "foto" atual da tela. Contém apenas o necessário para
// renderizar a UI. Imutável fora do Reduce — só o Reducer
// pode alterar seus valores.


import Foundation
import ComposableArchitecture

@Reducer
struct ProjectFormFeature {
    
    @ObservableState
    struct State {
        var project: Project?
        var name: String = ""
        var description: String = ""
        var status: Project.ProjectStatus = .active
        var isEditing: Bool { project != nil }
         
    }
    
    enum Action: BindableAction {
        case binding(BindingAction<State>)
        case saveButtonTapped
        case delegate(Delegate)
        
        
        enum Delegate: Equatable {
            case projectSaved(Project)
        }
    }
    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
                
            case .binding:
                return .none
                
            case .saveButtonTapped:
                let project = Project(
                    id: state.project?.id ?? UUID(),
                    name: state.name,
                    description: state.description,
                    status: state.status,
                    team: state.project?.team ?? []
                )
                return .send(.delegate(.projectSaved(project)))
                
            case .delegate:
                return .none
                
            }
            
        }
        BindingReducer()
    }
    
}
