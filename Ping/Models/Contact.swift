//
//  Contact.swift
//  Ping
//
//  Created by Karim Sammouri on 12/1/25.
//

import Foundation

struct Contact: Identifiable {
    var id: String
    let phone: String
    
    let givenName: String
    let familyName: String
    let isOnPing: Bool
    
    var displayName: String {
        let full = [givenName, familyName].filter { !$0.isEmpty }.joined(separator: " ")
        return full.isEmpty ? "Unnamed Contact" : full
    }
}
