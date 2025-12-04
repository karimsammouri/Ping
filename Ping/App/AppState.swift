//
//  AppState.swift
//  Ping
//
//  Created by Karim Sammouri on 11/26/25.
//

import Foundation
import FirebaseAuth

@MainActor
class AppState: ObservableObject {
    @Published var isSetupComplete = false
    @Published var isAuthLoaded = false
    private var authHandle: AuthStateDidChangeListenerHandle?

    init() {
        authHandle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            self?.isSetupComplete = (user != nil)
            self?.isAuthLoaded = true
        }
    }
}

