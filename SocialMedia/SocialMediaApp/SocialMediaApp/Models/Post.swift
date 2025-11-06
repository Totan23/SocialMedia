//
//  Post.swift
//  SocialMediaApp
//
//  Created by Jonathan Pizzurro on 10/16/25.
//

import Foundation

/// Plain data model for a post. Non-isolated and Sendable for concurrency safety.
/// Matches the JSONPlaceholder `/posts` schema.
struct Post: Identifiable, Decodable, Equatable, Sendable {
    let userId: Int
    let id: Int
    let title: String
    let body: String
}

