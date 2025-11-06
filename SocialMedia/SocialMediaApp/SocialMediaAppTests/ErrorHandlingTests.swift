//
//  ErrorHandlingTests.swift
//  SocialMediaAppTests
//
//  Created by Jonathan Pizzurro on 10/16/25.
//

import XCTest
@testable import SocialMediaApp

@MainActor
final class ErrorHandlingTests: XCTestCase {

    func test_load_http_error_results_in_failed_state() async throws {
        let session = makeMockedSession()
        let client = URLSessionNetworkClient(session: session)
        let api = JSONPlaceholderService(client: client)

        /// Simulate 500 error on /posts
        URLProtocolMock.handler = { req in
            if req.url!.absoluteString.contains("/posts") {
                return (HTTPURLResponse(url: req.url!, statusCode: 500, httpVersion: nil, headerFields: nil)!, Data())
            } else {
                return (HTTPURLResponse(url: req.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!, Data("[]".utf8))
            }
        }

        let vm = FeedViewModel(api: api)
        let exp = expectation(description: "failed")

        vm.onStateChange = { state in
            if case .failed(let message) = state {
                let msg = message
                XCTAssertTrue(msg.contains("HTTP"))
                exp.fulfill()
            }
        }

        vm.load()
        await fulfillment(of: [exp], timeout: 1.0)
    }

    func test_load_empty_posts_results_in_empty_state() async throws {
        let session = makeMockedSession()
        let client = URLSessionNetworkClient(session: session)
        let api = JSONPlaceholderService(client: client)

        /// Return empty arrays for both endpoints
        URLProtocolMock.handler = { req in
            (HTTPURLResponse(url: req.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!, Data("[]".utf8))
        }

        let vm = FeedViewModel(api: api)
        let exp = expectation(description: "empty")

        vm.onStateChange = { state in
            if case .empty = state { exp.fulfill() }
        }

        vm.load()
        await fulfillment(of: [exp], timeout: 1.0)
    }
}
