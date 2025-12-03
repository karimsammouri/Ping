//
//  User.swift
//  Ping
//
//  Created by Karim Sammouri on 11/30/25.
//

import Foundation

// Represents a Ping user.
struct User {
    let id: String // phone number, E.164 format
    let name: String // contact name or chosen name
    let createdAt: Date
}
