//
//  FeedViewModel.swift
//  SocialMediaApp
//
//  Created by Jonathan Pizzurro on 10/16/25.
//

import Foundation

/// Isolated to the MainActor because it updates UI state and is observed by the ViewController.
@MainActor
final class FeedViewModel {

    enum State: Equatable {
        case idle
        case loading
        case loaded([Post])
        case empty
        case failed(String)
    }

    private let api: JSONPlaceholderServicing
    private var users: [User] = []

    /// Simple binding closure for the ViewController.
    private(set) var state: State = .idle {
        didSet { onStateChange?(state) }
    }

    var onStateChange: ((State) -> Void)?

    init(api: JSONPlaceholderServicing) {
        self.api = api
    }

    /// Loads posts and users concurrently, then merges them by userId.
    func load() {
        state = .loading

        Task { [weak self] in
            guard let self else { return }

            async let postsResult = api.fetchPosts()
            async let usersResult = api.fetchUsers()
            let (postsRes, usersRes) = await (postsResult, usersResult)

            switch (postsRes, usersRes) {
            case (.success(let posts), .success(let users)):
                self.users = users
                self.state = posts.isEmpty ? .empty : .loaded(posts)

            case (.failure(let error), _), (_, .failure(let error)):
                self.state = .failed(error.localizedDescription)
            }
        }
    }

    func refresh() {
        load()
    }

    /// Helper functions to map author info for each Post.
    func authorName(for post: Post) -> String {
        users.first(where: { $0.id == post.userId })?.name ?? "Unknown user"
    }

    func authorEmail(for post: Post) -> String {
        users.first(where: { $0.id == post.userId })?.email ?? "—"
    }
}
