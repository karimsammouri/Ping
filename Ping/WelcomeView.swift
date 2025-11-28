//
//  WelcomeView.swift
//  Ping
//
//  Created by Karim Sammouri on 11/25/25.
//

import SwiftUI

struct WelcomeView: View {
    var body: some View {
        VStack {
            Spacer()
            
            RoundedRectangle(cornerRadius: 30)
                .fill(Color(red: 0.52, green: 0.80, blue: 0.70))
                .frame(width: 160, height: 160)
                .overlay(
                    Text("PING")
                        .font(.custom("ProstoOne-Regular", size: 40))
                        .foregroundStyle(.white)
                        .dynamicTypeSize(.large)
                )
            
            Spacer()
            
            Text("Welcome to Ping")
                .font(.largeTitle)

            Text("Read our [Privacy Policy](policy). Tap \"Agree & Continue\" to accept the [Terms of Service](tos).")
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.top, 10)
                .padding(.horizontal, 20)
            
            Spacer()
            
            NavigationLink {
                EnterPhoneView()
            } label: {
                Text("Agree & Continue")
                    .font(.title)
            }
            
            Spacer()
        }
        .dynamicTypeSize(.xSmall ... .xxxLarge)
        .padding()
    }
}

#Preview {
    WelcomeView()
}
