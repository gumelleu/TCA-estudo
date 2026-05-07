//
//  TCA_ManagerApp.swift
//  TCA-Manager
//
//  Created by Gustavo Melleu on 06/05/26.
//

import SwiftUI
import ComposableArchitecture

@main
struct TCA_ManagerApp: App {
    var body: some Scene {
        WindowGroup {
            AppView(store: Store(initialState: AppFeature.State()) {
                AppFeature()
            })
        }
    }
}
