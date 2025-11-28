//
//  HomeView.swift
//  Ping
//
//  Created by Karim Sammouri on 11/26/25.
//

import SwiftUI
import FirebaseAuth

struct HomeView: View {
    var body: some View {
        VStack {
            Text("You are signed into Ping!")
            Button("Logout") {
                try? Auth.auth().signOut()
            }
        }
        .dynamicTypeSize(.xSmall ... .xxxLarge)
        .navigationBarHidden(true)
    }
}

#Preview {
    HomeView()
}
