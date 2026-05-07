//
//  ProjectsFeature.swift
//  TCA-Manager
//
//  Created by Gustavo Melleu on 06/05/26.
//

//tela de lista de projetos


// @Reducer
// Macro principal do TCA. Transforma esta struct numa Feature
// completa, gerando automaticamente as conformances necessárias.
// Todo arquivo de lógica no TCA começa com @Reducer.


// @ObservableState
// Faz com que a View observe o estado automaticamente.
// Quando qualquer propriedade mudar, só a parte da View que
// usa aquela propriedade será redesenhada



// State
// É a "foto" atual da tela. Contém apenas o necessário para
// renderizar a UI. Imutável fora do Reduce — só o Reducer
// pode alterar seus valores.


// Action
// O "vocabulário" desta tela — tudo que pode acontecer aqui
// está listado neste enum. Nenhuma mudança ocorre sem uma Action.


// IdentifiedArrayOf<Project>
// Coleção especial do TCA que combina Array + Dictionary.
// Acessa elementos pelo id em tempo O(1) — muito mais eficiente
// que um Array normal que precisaria varrer todos os elementos.
// Essencial para listas no TCA onde elementos são atualizados
// por id. Neste arquivo: lista de projetos da tela principal.


// @Presents (dois simultâneos)
// O TCA permite múltiplos @Presents no mesmo State.
// Cada um controla um sheet independente. nil = fechado.
// Neste arquivo: sheet do formulário E sheet do detalhe.
// Só um pode estar aberto por vez na prática — mas ambos
// são representados no estado para clareza e testabilidade.


// PresentationAction
// Action especial usada com @Presents. Envolve as actions
// do filho apresentado e adiciona os casos .presented e .dismiss.
// Neste arquivo: actions do ProjectFormFeature e ProjectDetailFeature.



// .ifLet (encadeado)
// Ativa o Reducer filho apenas quando o estado não é nil.
// Podem ser encadeados — um para cada @Presents no State.
// Neste arquivo: ProjectFormFeature e ProjectDetailFeature.



// updateOrAppend
// Método do IdentifiedArray que verifica pelo id:
// se o elemento já existe → atualiza | se não existe → adiciona.
// Perfeito para o fluxo de criar e editar com uma só action.
// Neste arquivo: usado ao salvar um projeto novo ou editado.



// Delegate interception
// O pai intercepta delegates dos filhos com pattern matching
// aninhado: .projectForm(.presented(.delegate(.projectSaved)))
// Neste arquivo: captura o projeto salvo e atualiza a lista.

import ComposableArchitecture
import Foundation

@Reducer
struct ProjectsFeature {
    
    
    //State
    //Estados completo da tela de lista de projetos
    @ObservableState
    struct State {
        
        // IdentifiedArrayOf é mais eficiente que [Project] comum
        // Permite busca e atualização por id
        var projects: IdentifiedArrayOf<Project> = []
        var isLoading: Bool = false
        
        // Dois @Presents independentes — cada um controla um sheet.
        // nil = sheet fechado | valor = sheet aberto com aquele estado.
        @Presents var projectForm: ProjectFormFeature.State? = nil
        @Presents var projectDetail: ProjectDetailFeature.State? = nil
    }

    //Action
    // Todas as ações possíveis nesta tela.
    enum Action {
        case onAppear                                                       // view apareceu → carrega projetos
        case addProjectTapped                                               // botão + tocado → abre form vazio
        case projectTapped(Project)                                         // projeto tocado → abre detalhe
        case deleteProject(IndexSet)                                        // swipe delete na lista
        case projectForm(PresentationAction<ProjectFormFeature.Action>)     // actions do sheet de formulário
        case projectDetail(PresentationAction<ProjectDetailFeature.Action>) // actions do sheet de detalhe
    }

    
    //Reducer
    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {

                
                
                
            // View apareceu → carrega os projetos
            case .onAppear:
                state.projects = IdentifiedArray(uniqueElements: Project.mocks)
                return .none
                
                
            // Abre o formulário em modo "criar" (project: nil).
            // Atribuir valor ao @Presents abre o sheet automaticamente.
            case .addProjectTapped:
                state.projectForm = ProjectFormFeature.State(project: nil)
                return .none
                
                
            // Abre o detalhe do projeto tocado.
            // Passa o projeto selecionado como estado inicial do filho.
            case .projectTapped(let project):
                state.projectDetail = ProjectDetailFeature.State(project: project)
                return .none

                
            // Remove o projeto na posição indicada pelo swipe delete.
            // IndexSet contém os índices selecionados para deletar.
            case .deleteProject(let indexSet):
                state.projects.remove(atOffsets: indexSet)
                return .none

                
            // Intercepta o delegate do ProjectFormFeature.
            // updateOrAppend: atualiza se já existe, adiciona se é novo.
            // Atribuir nil ao @Presents fecha o sheet automaticamente.
            case .projectForm(.presented(.delegate(.projectSaved(let project)))):
                state.projects.updateOrAppend(project)
                state.projectForm = nil
                return .none

                
            // Actions dos filhos não tratadas explicitamente acima.
            // Os .ifLet já as processaram — aqui só retorna .none.
            case .projectForm, .projectDetail:
                return .none
            }
        }
        
        // .ifLet ativa o ProjectFormFeature só enquanto o sheet está aberto.
        .ifLet(\.$projectForm, action: \.projectForm) {
            ProjectFormFeature()
        }
        
        
        // .ifLet ativa o ProjectDetailFeature só enquanto o sheet está aberto.
        .ifLet(\.$projectDetail, action: \.projectDetail) {
            ProjectDetailFeature()
        }
    }
}
