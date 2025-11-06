//
//  FeedViewModelTests.swift
//  SocialMediaAppTests
//
//  Created by Jonathan Pizzurro on 10/16/25.
//

import XCTest
@testable import SocialMediaApp

/// Marked @MainActor because FeedViewModel itself is @MainActor.
@MainActor
final class FeedViewModelTests: XCTestCase {

    func test_load_success_goes_to_loaded_and_resolves_author() async throws {
        /// Mock networking
        let session = makeMockedSession()
        let client = URLSessionNetworkClient(session: session)
        let api = JSONPlaceholderService(client: client)

        URLProtocolMock.handler = { req in
            let url = req.url!.absoluteString
            if url.contains("/posts") {
                let d = #"[{"userId":1,"id":1,"title":"hello","body":"x"}]"#.data(using: .utf8)!
                return (HTTPURLResponse(url: req.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!, d)
            } else if url.contains("/users") {
                let d = #"[{"id":1,"name":"Alice","username":"a","email":"alice@example.com"}]"#.data(using: .utf8)!
                return (HTTPURLResponse(url: req.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!, d)
            }
            return (HTTPURLResponse(url: req.url!, statusCode: 404, httpVersion: nil, headerFields: nil)!, Data())
        }

        let vm = FeedViewModel(api: api)
        let exp = expectation(description: "loaded")

        vm.onStateChange = { state in
            if case .loaded(let posts) = state {
                XCTAssertEqual(posts.count, 1)

                let post = posts[0]
                /// Copy isolated values before using XCTAssert (Swift 6 rule)
                let title: String = post.title
                let author: String = vm.authorName(for: post)
                let email: String = vm.authorEmail(for: post)

                XCTAssertEqual(title, "hello")
                XCTAssertEqual(author, "Alice")
                XCTAssertEqual(email, "alice@example.com")
                exp.fulfill()
            }
        }

        vm.load()
        await fulfillment(of: [exp], timeout: 1.0)
    }
}
