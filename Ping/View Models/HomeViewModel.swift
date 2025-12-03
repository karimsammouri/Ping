//
//  HomeViewModel.swift
//  Ping
//
//  Created by Karim Sammouri on 11/30/25.
//

import Foundation

class HomeViewModel: ObservableObject {
    @Published var searchText = ""
    @Published var contacts: [PingContact] = []
    @Published var inviteList: [InviteContact] = []
    
    var filteredContacts: [PingContact] {
        if searchText.isEmpty { return contacts }
        return contacts.filter {
            $0.name.lowercased().contains(searchText.lowercased()) }
    }
    
    init() {
        loadMockData()
    }
    
    private func loadMockData() {
        contacts = [
            .init(name: "Mom", lastPingDescription: "Pinged you 1 minute ago", isMuted: false),
            .init(name: "Sam Vaughan", lastPingDescription: "You pinged 3 minutes ago", isMuted: true),
            .init(name: "Charles Cuffaro", lastPingDescription: "Pinged you 2 hours ago", isMuted: false),
            .init(name: "Mitch Brewer", lastPingDescription: "You pinged 1 day ago", isMuted: false),
            .init(name: "Sara Sammouri", lastPingDescription: "Pinged you 1 day ago", isMuted: true)
        ]

        inviteList = [
            InviteContact(name: "Me", phone: "+15135932331"),
            InviteContact(name: "Zach Carlo", phone: "+16145123849")
        ]
    }
}
