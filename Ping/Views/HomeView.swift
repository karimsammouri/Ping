//
//  HomeView.swift
//  Ping
//
//  Created by Karim Sammouri on 11/26/25.
//

import SwiftUI
import FirebaseAuth

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    
    var body: some View {
        VStack(spacing: 0) {
            // Navigation bar
            Color.pingGreen
                .frame(height: 120)
                .overlay(
                    ZStack {
                        Text("PING")
                            .font(.custom("ProstoOne-Regular", size: 32))
                            .foregroundStyle(.white)
                            .dynamicTypeSize(.large)
                        
                        HStack {
                            Spacer()
                            
                            Button {
                                // Go to SettingsView
                                // Temporary logout
                                try? Auth.auth().signOut()
                            } label: {
                                Image(systemName: "gearshape")
                                    .font(.title3)
                                    .bold()
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 20)
                            }
                        }
                    }
                    .padding(.top, 55)
                )
            
            // Search bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.gray)
                
                TextField("Search", text: $viewModel.searchText)
            }
            .padding(10)
            .background(Color(.systemGray5))
            .cornerRadius(15)
            .padding()
            
            // Scroll view
            ScrollView {
                LazyVStack(spacing: 0) {
                    // Ping contacts
                    if viewModel.contacts.isEmpty {
                        Text("None of your contacts are on Ping")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                            .padding(.top, 30)
                    } else {
                        if viewModel.filteredContacts.isEmpty {
                            Text("No Ping contacts match your search")
                                .font(.headline)
                                .foregroundStyle(.secondary)
                                .padding(.top, 30)
                        } else {
                            ForEach(viewModel.filteredContacts) { contact in
                                contactRow(contact)
                                Divider()
                                    .padding(.leading)
                            }
                        }
                    }
                    
                    // Invite list
                    if !viewModel.filteredInviteContacts.isEmpty {
                        Text("Invite To Ping")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .padding(.top, 30)
                        
                        ForEach(viewModel.filteredInviteContacts) { contact in
                            inviteRow(contact)
                            Divider()
                                .padding(.leading)
                        }
                    }
                }
            }
            .padding(.bottom, 1)
        }
        .dynamicTypeSize(.xSmall ... .xxxLarge)
        .navigationBarHidden(true)
        .ignoresSafeArea(edges: .top)
    }
    
    // MARK: - Components
    
    // Ping contact row
    private func contactRow(_ contact: Contact) -> some View {
        HStack {
            // Name and ping description
            VStack(alignment: .leading) {
                Text(contact.displayName)
                    .font(.headline)
                
                Text(/*contact.lastPingDescription*/"You pinged 1 min ago")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            // Ping actions
            Button {
                // Ping button action
            } label: {
                Image(systemName: "bell")
                    .font(.title3)
                    .foregroundStyle(.gray)
                    .frame(width: 30)
            }
            
            Button {
                // Mute toggle
            } label: {
                Image(systemName: /*contact.isMuted ? "speaker.slash" :*/ "speaker.wave.2")
                    .font(.title3)
                    .foregroundStyle(.gray)
                    .frame(width: 30)
            }
        }
        .padding()
        .frame(height: 70)
    }
    
    // Invite list row
    private func inviteRow(_ contact: Contact) -> some View {
        HStack {
            Text(contact.displayName)
                .font(.headline)
            
            Spacer()
            
            Button("Invite") {
                invite(contact)
            }
        }
        .padding()
        .frame(height: 50)
    }
    
    @MainActor
    private func invite(_ contact: Contact) {
        let body = "You've been pinged!\n\nDownload Ping on the App Store to start pinging your friends."
        let encodedBody = body.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        if let url = URL(string: "sms:\(contact.phone)&body=\(encodedBody)") {
            UIApplication.shared.open(url)
        }
    }
}

#Preview {
    HomeView()
}
