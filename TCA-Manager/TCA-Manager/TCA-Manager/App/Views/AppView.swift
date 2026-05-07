//
//  AppView.swift
//  TCA-Manager
//
//  Created by Gustavo Melleu on 06/05/26.
//

//Controlador visual do app

// @Bindable var store
// Propriedade wrapper do TCA que conecta a View ao Store.
// Permite ler o estado com store.propriedade e disparar
// ações com store.send(.action). O @Bindable também habilita
// o uso de $store para criar bindings nos componentes SwiftUI.
// Neste arquivo: lê store.flow para decidir qual tela mostrar.


// StoreOf<AppFeature>
// Tipo do Store tipado para o AppFeature. O Store é o motor
// em tempo de execução — ele guarda o estado atual, processa
// as actions e notifica a View quando algo muda.
// Neste arquivo: Store raiz do app, criado no TCA_ManagerApp.


// Navegação por Estado (switch store.flow)
// É declarativa — a View observa o estado e renderiza a tela
// correspondente. Quando o Reducer muda o flow, a View troca
// de tela automaticamente sem nenhum código de navegação.
// Neste arquivo: .auth → Login | .profile → Perfil | .projects → Projetos


// store.scope(state:action:)
// "Fatia" o Store do pai para passar apenas a parte relevante
// para cada View filho. A LoginView não precisa saber nada
// sobre projetos — recebe apenas o Store do Login.
// Regra: cada View recebe exatamente o Store que ela precisa.
// Neste arquivo: scope para Login e scope para Projects.


// $store.scope (com $)
// Versão Binding do scope — usada com sheets e modais.
// Quando o estado do createProfile vira nil no AppFeature,
// o sheet fecha automaticamente sem código imperativo.
// Neste arquivo: controla o sheet do CreateProfileView.


// store.send(.action)
// Única forma da View se comunicar com o Reducer.
// A View nunca muta o estado diretamente — apenas envia
// uma intenção e o Reducer decide o que fazer.
// Neste arquivo: envia .continueToProjectsTapped ao tocar no botão.


import SwiftUI
import ComposableArchitecture

struct AppView: View {
    
    //Store tipado para AppFeature
    //@Bindable permite usar $store para bindings e store.send() para actions
    @Bindable var store: StoreOf<AppFeature>

    var body: some View {
        Group {
            
            //Navegacao por estado: o switch observa store.flow e renderiza
            // a tela correspondente. Quando o Reducer muda o flow
            switch store.flow {
                
                
            //Auth
            // Usuário não autenticado → mostra tela de Login.
            // store.scope fatia o Store para passar apenas a parte do Login.
            case .auth:
                LoginView(store: store.scope(state: \.login, action: \.login))
                
                
            //Profile
            // Usuário autenticado → mostra tela de boas-vindas com dados do perfil.
            // O User vem diretamente do enum Flow — sem busca adicional no estado.
            case .profile(let user):
                VStack(spacing: 24) {
                    Text("Bem-vindo!")
                        .font(.largeTitle)
                        .bold()

                    Text(user.name)
                        .font(.title2)

                    Text(user.role)
                        .foregroundStyle(.secondary)
                    
                    
                    // store.send() é a única forma de comunicar com o Reducer.
                    // A View não muta nada — só envia a intenção.
                    Button("Continuar para Projetos") {
                        store.send(.continueToProjectsTapped)
                    }
                    .buttonStyle(.borderedProminent)
                }
                
            //Projects
            // Usuário avançou para a tela principal.
            // store.scope fatia o Store para passar apenas a parte dos projetos.
            case .projects:
                ProjectsView(store: store.scope(state: \.projects, action: \.projects))
            }
        }
        
        
        // Sheet controlado pelo estado @Presents do AppFeature.
        // $store.scope com $ cria um Binding — quando createProfile
        // vira nil no Reducer, o sheet fecha automaticamente.
        .sheet(
            item: $store.scope(state: \.createProfile, action: \.createProfile)
        ) { profileStore in
            // profileStore é o Store já fatiado para o CreateProfileFeature.
            CreateProfileView(store: profileStore)
        }
    }
}
