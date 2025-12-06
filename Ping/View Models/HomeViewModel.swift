//
//  HomeViewModel.swift
//  Ping
//
//  Created by Karim Sammouri on 11/30/25.
//

import Foundation

@MainActor
class HomeViewModel: ObservableObject {
    @Published var searchText: String = ""
    @Published var contacts: [Contact] = []
    @Published var inviteList: [Contact] = []
    
    private let contactService = ContactService()
    
    var filteredContacts: [Contact] {
        if searchText.isEmpty { return contacts }
        return contacts.filter {
            $0.displayName.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var filteredInviteContacts: [Contact] {
        if searchText.isEmpty { return inviteList }
        return inviteList.filter {
            $0.displayName.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    init() {
        Task {
            await loadContacts()
        }
    }
    
    func loadContacts() async {
        // 1. Ask for permission
        let granted = await contactService.requestAccess()
        
        if !granted {
            print("Contact access denied")
            return
        }
        
        // 2. Fetch all iPhone contacts (async off-main thread)
        let allContacts = await contactService.fetchContacts()
        
        // 3. Sort by last name (fallback to first name
        let sorted = allContacts.sorted { a, b in
            let keyA = sortKey(for: a)
            let keyB = sortKey(for: b)

            return keyA.localizedCaseInsensitiveCompare(keyB) == .orderedAscending
        }
        
        // TEMP: No Firebase matching yet → all users go in invite list
        inviteList = sorted
        contacts = loadMockData() // later this will be Firebase-matched users
    }
    
    private func sortKey(for contact: Contact) -> String {
        // 1. Extract names and remove extra spaces
        let last = contact.familyName.trimmingCharacters(in: .whitespacesAndNewlines)
        let first = contact.givenName.trimmingCharacters(in: .whitespacesAndNewlines)

        // 2. Build "last-name-first" base string
        let base: String
        if !last.isEmpty {
            base = "\(last) \(first)"
        } else if !first.isEmpty {
            // No last name → sort by first name
            base = first
        } else {
            // Unnamed → force bottom
            return "4_unnamed_contact"
        }

        // 3. Strip punctuation and only keep letters, numbers, and middle spaces
        let cleaned = base
            .replacingOccurrences(of: "[()\\[\\]{}]", with: "", options: .regularExpression)
            .replacingOccurrences(of: "[^\\p{L}\\p{N} ]", with: "", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        // 4. Categorize based on first alphabetical character
        guard let firstChar = cleaned.first else { return "4_unnamed_contact" } // Empty; treat as unnamed

        if firstChar.isLetter {
            return "1_\(cleaned)"   // Alphabetic
        }
        if firstChar.isNumber {
            return "2_\(cleaned)"   // Numeric
        }
        return "3_\(cleaned)"       // Symbolic
    }

    private func loadMockData() -> [Contact] {
        return [
            .init(id: "1", phone: "1", givenName: "Mom", familyName: "", isOnPing: true),
            .init(id: "2", phone: "2", givenName: "Charlie Cuffaro", familyName: "", isOnPing: true),
            .init(id: "3", phone: "3", givenName: "Sara Sammouri", familyName: "", isOnPing: true),
            .init(id: "4", phone: "4", givenName: "Mitch Brewer", familyName: "", isOnPing: true)
        ]
    }
}
