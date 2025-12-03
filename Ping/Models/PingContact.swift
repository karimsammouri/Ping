//
//  PingContact.swift
//  Ping
//
//  Created by Karim Sammouri on 11/30/25.
//

import Foundation

// Represents a contact in the user's device, whether or not they use Ping.
//struct PingContact {
//    let id: String // phone number, E.164 format
//    let name: String // contact name or chosen name
//    
//    // Ping-specific info (only if they use Ping)
//    var usesPing: Bool // whether this contact is a Ping user
//    var isMuted: Bool // whether user muted this contact
//    
//    // Messaging / status
//    let lastPing: Date? // timestamp of last ping
//    var lastPingDescription: String? // "Pinged you 2 hours ago"
//}

struct PingContact: Identifiable {
    let id = UUID()
    let name: String
    let lastPingDescription: String   // "Pinged you 2 hours ago" OR "You pinged 3 minutes ago"
    var isMuted: Bool
}
