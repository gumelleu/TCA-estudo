//
//  AppFeature.swift
//  TCA-Manager
//
//  Created by Gustavo Melleu on 06/05/26.
//


// Raiz do app / controla o fluxo de telas


// Flow (enum de navegação)
// Em vez de booleanos espalhados (isLoggedIn, showProfile...),
// o TCA usa um enum para representar EXATAMENTE onde o usuário
// está. Só um caso pode existir por vez — sem estados ambíguos.
// Neste arquivo: .auth → .profile(User) → .projects(User)
//

// Scope
// Conecta um Reducer filho ao pai. O pai "fatia" seu próprio
// State e Action e entrega para o filho gerenciar. O filho
// não sabe que existe um pai — trabalha de forma isolada.
// Neste arquivo: LoginFeature e ProjectsFeature como filhos.


// @Presents
// Propriedade wrapper do TCA para estados opcionais que
// controlam sheets e modais. nil = fechado, .some = aberto.
// O TCA gerencia o ciclo de vida automaticamente.
// Neste arquivo: sheet de criação de perfil.


// PresentationAction
// Action especial usada com @Presents. Envolve as actions
// do filho apresentado e adiciona os casos .presented e .dismiss.
// Neste arquivo: ações do CreateProfileFeature no sheet.


// .ifLet
// Ativa o Reducer filho apenas quando o estado não é nil.
// Quando o sheet fecha (estado vira nil), o filho é desativado.
// Neste arquivo: CreateProfileFeature ativo só com sheet aberto.


// Delegate interception
// O pai intercepta delegates dos filhos usando pattern matching
// aninhado: .login(.delegate(.loginSucceeded(let user)))
// Isso é como o pai "ouve" o filho sem acoplamento direto.



import ComposableArchitecture
import Foundation

@Reducer
struct AppFeature {

    
    //Flow
    //Enum que representa onde o usuario esta no app
    //o AppView observa essa variavel e renderiza a tela correta
    enum Flow: Equatable {
        //telas ...
        case auth
        case profile(User)
        case projects(User)
    }
    
    //State
    //Estado global do app.COntem o flow atual e os estados dos filhos - cada filho gerencia seu próprio pedaco
    @ObservableState
    struct State {
        var flow: Flow = .auth
        var login = LoginFeature.State()
        var projects = ProjectsFeature.State()
        @Presents var createProfile: CreateProfileFeature.State? = nil
    }
    
    //Action
    //Actions do pai + encaminhamento das actions dos filhos
    enum Action {
        case login(LoginFeature.Action)   //actions do filgo login
        case createProfile(PresentationAction<CreateProfileFeature.Action>)  //actions do sheet
        case showCreateProfileTapped    //abrir sheet de cadastro
        case continueToProjectsTapped   //avancar do perfil para projetos
        case logoutTapped               //voltar para tela de auth
        case projects(ProjectsFeature.Action)    //actions do filho Projects
    }

    
    
    //Reducer
    var body: some Reducer<State, Action> {
        
        // Scope conecta LoginFeature ao AppFeature.
        // state: \.login → filho gerencia apenas a fatia "login" do State
        // action: \.login → actions do filho passam por este canal
        Scope(state: \.login, action: \.login) {
            LoginFeature()
        }
        
        //Scope conecta ProjectsFeature ao AppFeature
        Scope(state: \.projects, action: \.projects) {
            ProjectsFeature()
        }
        
        
        Reduce { state, action in
            switch action {

            //Intercepta o delegate do LoginFeature
            //Quando login ok -> avanca para tela de perfil
            case .login(.delegate(.loginSucceeded(let user))):
                state.flow = .profile(user)
                return .none
                
                
                
            // Intercepta o delegate do LoginFeature.
            // Quando usuário quer criar conta → abre o sheet.
            // @Presents: atribuir valor ≠ nil abre o sheet automaticamente.
            case .login(.delegate(.createAccountTapped)):
                state.createProfile = CreateProfileFeature.State()
                return .none
                
                
            // Intercepta o delegate do CreateProfileFeature (via sheet).
            // Perfil criado → fecha o sheet (nil) e avança para perfil.
            case .createProfile(.presented(.delegate(.profileCreated(let user)))):
                state.createProfile = nil
                state.flow = .profile(user)
                return .none
                
            // Usuário tocou em "Continuar" na tela de perfil.
            // Pattern matching no flow para extrair o User antes de avançar.
            case .continueToProjectsTapped:
                if case .profile(let user) = state.flow {
                    state.flow = .projects(user)
                }
                return .none

            // Logout → reseta o flow e limpa o estado do Login.
            case .logoutTapped:
                state.flow = .auth
                state.login = LoginFeature.State()
                return .none

            // Actions dos filhos não tratadas explicitamente acima.
            // Os Scopes já as processaram — aqui só retorna .none.
            case .login, .createProfile, .showCreateProfileTapped, .projects:
                return .none
            
            }
        }
        
        // .ifLet ativa o CreateProfileFeature só enquanto o sheet está aberto.
        // Quando createProfile vira nil (sheet fecha), o Reducer filho para.
        .ifLet(\.$createProfile, action: \.createProfile) {
            CreateProfileFeature()
        }
    }
}
