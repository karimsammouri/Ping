//
//  Ping.swift
//  Ping
//
//  Created by Karim Sammouri on 11/30/25.
//

import Foundation

// Represents a ping.
struct Ping {
    let id: String // Firebase auto ID
    let from: String // Phone number
    let to: String // Phone number
    let cratedAt: Date
    let description: String // "Pinged you 5 minutes ago"
}
