//
//  SplashView.swift
//  Ping
//
//  Created by Karim Sammouri on 11/29/25.
//

import SwiftUI

struct SplashView: View {
    var body: some View {
        ZStack {
            // Background
            Color.pingGreen
                .ignoresSafeArea()
            
            // Ping text
            Text("PING")
                .font(.custom("ProstoOne-Regular", size: 60))
                .foregroundStyle(.white)
                .dynamicTypeSize(.large)
        }
    }
}

#Preview {
    SplashView()
}
