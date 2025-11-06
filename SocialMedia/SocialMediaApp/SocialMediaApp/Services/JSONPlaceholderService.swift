//
//  JSONPlaceholderService.swift
//  SocialMediaApp
//
//  Created by Jonathan Pizzurro on 10/16/25.
//

import Foundation

/// Abstraction layer between ViewModel and NetworkClient.
/// Keeps endpoint definitions and data-fetching logic encapsulated here.
protocol JSONPlaceholderServicing {
    func fetchPosts() async -> Result<[Post], APIError>
    func fetchUsers() async -> Result<[User], APIError>
}

/// Production implementation of JSONPlaceholderServicing.
/// Uses dependency injection for testability.
final class JSONPlaceholderService: JSONPlaceholderServicing {
    private let client: NetworkClient
    init(client: NetworkClient) { self.client = client }

    /// Fetches all posts from JSONPlaceholder.
    func fetchPosts() async -> Result<[Post], APIError> {
        await client.request(JSONPlaceholderEndpoint.posts, as: [Post].self)
    }

    /// Fetches all users from JSONPlaceholder.
    func fetchUsers() async -> Result<[User], APIError> {
        await client.request(JSONPlaceholderEndpoint.users, as: [User].self)
    }
}
