//
//  HomeView.swift
//  Ping
//
//  Created by Karim Sammouri on 11/26/25.
//

import SwiftUI
import FirebaseAuth

struct HomeView: View {
    @State private var searchText = ""
    
    // Mock data; replace with Firebase later
    @State private var contacts: [PingContact] = [
        .init(name: "Mom", lastPing: "1 minute ago", isMuted: false),
        .init(name: "Sam Vaughan", lastPing: "3 minutes ago", isMuted: true),
        .init(name: "Charles Cuffaro", lastPing: "2 hours ago", isMuted: false),
        .init(name: "Mitch Brewer", lastPing: "1 day ago", isMuted: false),
        .init(name: "Sara Sammouri", lastPing: "1 day ago", isMuted: true)
    ]
    
    @State private var inviteList: [String] = [
        "Dad", "Ben Lovick"
    ]
    
    var filteredContacts: [PingContact] {
        if searchText.isEmpty { return contacts }
        return contacts.filter { $0.name.lowercased().contains(searchText.lowercased())
        }
    }
    
    var body: some View {
        VStack(spacing: 0){
            header
            
            searchBar
            
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(filteredContacts) {
                        contact in
                        contactRow(contact)
                        Divider()
                            .padding(.leading, 15)
                    }
                    
                    if !inviteList.isEmpty {
                        inviteSectionHeader
                    }
                    
                    ForEach(inviteList, id: \.self) { name in
                        inviteRow(name)
                        Divider()
                            .padding(.leading, 15)
                    }
                }
            }
            
            Text("You are signed into Ping!")
            Button("Logout") {
                try? Auth.auth().signOut()
            }
        }
        .dynamicTypeSize(.xSmall ... .xxxLarge)
        .navigationBarHidden(true)
        .ignoresSafeArea(edges: .top)
    }
    
    // MARK: - Components
    
    private var header: some View {
        ZStack {
            Color.pingGreen
                .frame(height: 110)
            
            HStack {
                Spacer()
                
                Text("PING")
                    .font(.custom("ProstoOne-Regular", size: 32))
                    .foregroundStyle(.white)
                
                Spacer()
                
                Button {
                    // Go to SettingsView
                } label: {
                    Image(systemName: "gearshape")
                        .font(.title2)
                        .foregroundStyle(.white)
                        .padding(.trailing, 20)
                }
            }
            .padding(.top, 40)
        }
    }
    
    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.gray)
            
            TextField("Search", text: $searchText)
            
            Image(systemName: "mic")
                .foregroundStyle(.gray)
        }
        .padding(12)
        .background(Color(.systemGray5))
        .cornerRadius(12)
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
    
    private func contactRow(_ contact: PingContact) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text(contact.name)
                    .font(.headline)
                
                Text("Pinged you \(contact.lastPing)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            Button {
                // Ping button action
            } label: {
                Image(systemName: "bell")
                    .font(.title3)
                    .foregroundStyle(.gray)
            }
            .padding(.horizontal, 4)
            
            Button {
                // Mute toggle
            } label: {
                Image(systemName: contact.isMuted ? "speaker.slash" : "speaker.wave.2")
                    .font(.title3)
                    .foregroundStyle(.gray)
            }
        }
        .padding(.horizontal)
        .frame(height: 60)
    }
    
    private var inviteSectionHeader: some View {
        Text("Invite To Ping")
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.vertical, 10)
    }
    
    private func inviteRow(_ name: String) -> some View {
        HStack {
            Text(name)
                .font(.headline)
            
            Spacer()
            
            Button("Invite") {
                // Invite action
            }
        }
        .padding(.horizontal)
        .frame(height: 50)
    }
}

// MARK: - Model

struct PingContact: Identifiable {
    let id = UUID()
    let name: String
    let lastPing: String
    var isMuted: Bool
}

#Preview {
    HomeView()
}
