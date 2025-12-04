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
            $0.displayName.lowercased().contains(searchText.lowercased()) }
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
    
//    private func sortKey(for c: Contact) -> String {
//        // 1. Determine base name to sort on
//        let base: String
//
//        if !c.familyName.isEmpty && !c.familyName.first!.isNumber {
//            // Normal last name (starts with letter)
//            base = c.familyName
//        } else if !c.givenName.isEmpty {
//            // Use given name if last name is missing OR starts with a number
//            base = c.givenName
//        } else {
//            // Unnamed contact → force to bottom
//            return "zzz_unnamed_contact"
//        }
//
//        // 2. Normalize name for sorting (strip punctuation)
//        let cleaned = base
//            .replacingOccurrences(of: "[()\\[\\]{}]", with: "", options: .regularExpression)
//            .replacingOccurrences(of: "[^A-Za-z0-9 ]", with: "", options: .regularExpression)
//            .trimmingCharacters(in: .whitespacesAndNewlines)
//            .lowercased()
//
//        return cleaned
//    }
    
    private func sortKey(for c: Contact) -> String {
        // 1. Determine preferred sort base: last name first
        let rawLast = c.familyName.trimmingCharacters(in: .whitespacesAndNewlines)
        let rawFirst = c.givenName.trimmingCharacters(in: .whitespacesAndNewlines)

        // 2. Construct a normalized "last name first" key
        let base: String
        if !rawLast.isEmpty {
            base = "\(rawLast) \(rawFirst)"
        } else if !rawFirst.isEmpty {
            // No last name → sort by first name
            base = rawFirst
        } else {
            // Unnamed → force bottom
            return "4_unnamed_contact"
        }

        // 3. Clean for sorting (strip punctuation)
        let cleaned = base
            .replacingOccurrences(of: "[()\\[\\]{}]", with: "", options: .regularExpression)
            .replacingOccurrences(of: "[^A-Za-z0-9 ]", with: "", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        // 4. Categorize based on first alphabetical character
        guard let first = cleaned.first else { return "4_unnamed_contact" }

        if first.isLetter {
            return "1_\(cleaned)"   // Alphabetic
        }
        if first.isNumber {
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
