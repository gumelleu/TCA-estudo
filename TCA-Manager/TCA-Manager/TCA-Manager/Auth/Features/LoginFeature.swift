//
//  LoginFeature.swift
//  TCA-Manager
//
//  Created by Gustavo Melleu on 06/05/26.
//

//tela de autenticacao do usuário

// @Reducer
// Macro principal do TCA. Transforma esta struct numa Feature
// completa, gerando automaticamente as conformances necessárias.
// Todo arquivo de lógica no TCA começa com @Reducer.

// State
// É a "foto" atual da tela. Contém apenas o necessário para
//renderizar a UI. Imutável fora do Reduce — só o Reducer
// pode alterar seus valores.
// Neste arquivo: campos do formulário + estados de carregamento.


// Action
// O "vocabulário" desta tela — tudo que pode acontecer aqui
// está listado neste enum. Nenhuma mudança ocorre sem uma Action.
// Neste arquivo: toques nos botões + comunicação com o pai.

// Reduce { }
// Onde ficam as regras de negócio. Recebe o estado atual e
// uma action, decide como o estado muda e que efeito executar.

// .run { }
// Executa trabalho assíncrono (timer, API, etc) fora do Reducer.
// Ao finalizar, envia uma nova Action com o resultado.


// Delegate Actions
// Canal de comunicação filho → pai. O LoginFeature anuncia
// o resultado sem saber quem vai tratar — o AppFeature ouve.
// Neste arquivo: loginSucceeded(User), createAccountTapped.

// BindableAction + BindingReducer()
// Permitem conectar os TextFields diretamente ao State com $store.
// Sem isso, seria necessária uma Action para cada tecla digitada.


import ComposableArchitecture
import Foundation

@Reducer
struct LoginFeature {

    // State
    // "Foto" atual da tela de login
    @ObservableState
    struct State {
        var username: String = ""
        var password: String = ""
        var isLoading: Bool = false
        var errorMessage: String? = nil
    }

    // Action
    //Tudo que pode aconteder nesta tela
    enum Action: BindableAction {
        case binding(BindingAction<State>) // necessário para o BindableAction funcionar
        case loginButtonTapped             // usuário tocou em "Entrar"
        case createAccountButtonTapped     // usuário tocou em "Criar Conta"
        case delegate(Delegate)            // sinalização para o pai (AppFeature)

        // Ações que o AppFeature vai ouvir e tratar.
        enum Delegate: Equatable {
            case loginSucceeded(User)  // autenticação ok → passa o usuário logado
            case createAccountTapped   // usuário quer se cadastrar
        }
    }

    
    //Reducer
    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
                
            // Binding trata automaticamente as mudanças dos TextFields.
            case .binding:
                return .none

            case .loginButtonTapped:
                guard !state.username.isEmpty, !state.password.isEmpty else {
                    state.errorMessage = "Preencha todos os campos"
                    return .none
                }
                state.isLoading = true
                state.errorMessage = nil
                return .run { send in
                    try await Task.sleep(for: .seconds(1))
                    await send(.delegate(.loginSucceeded(User.mock)))
                }

            case .createAccountButtonTapped:
                return .send(.delegate(.createAccountTapped))

            case .delegate:
                return .none
            }
        }

        // BindingReducer processa as mudanças dos campos de texto.
        // Sempre posicionado após o Reduce { } — padrão do TCA.
        BindingReducer()
    }
}




