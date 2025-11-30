//
//  PingApp.swift
//  Ping
//
//  Created by Karim Sammouri on 11/25/25.
//

import SwiftUI

@main
struct PingApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    @StateObject private var appState = AppState()
    
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                if !appState.isAuthLoaded {
                    SplashView()
                } else if appState.isSetupComplete {
                    HomeView()
                } else {
                    WelcomeView()
                }
            }
            .environmentObject(appState)
        }
    }
}
