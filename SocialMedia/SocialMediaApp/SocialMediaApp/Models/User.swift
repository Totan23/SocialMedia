//
//  User.swift
//  SocialMediaApp
//
//  Created by Jonathan Pizzurro on 10/16/25.
//

import Foundation

/// Plain data model for a user. Non-isolated and Sendable.
/// Matches the JSONPlaceholder `/users` schema.
struct User: Identifiable, Decodable, Equatable, Sendable {
    let id: Int
    let name: String
    let username: String
    let email: String
}

