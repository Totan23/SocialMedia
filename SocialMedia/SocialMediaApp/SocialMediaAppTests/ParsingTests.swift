//
//  ParsingTests.swift
//  SocialMediaAppTests
//
//  Created by Jonathan Pizzurro on 10/16/25.
//

import XCTest
@testable import SocialMediaApp

final class ParsingTests: XCTestCase {

    func test_decodes_post() throws {
        let data = #"[{"userId":1,"id":10,"title":"hello","body":"world"}]"#.data(using: .utf8)!
        let posts = try JSONDecoder().decode([Post].self, from: data)
        XCTAssertEqual(posts.count, 1)
        XCTAssertEqual(posts.first?.id, 10)
        XCTAssertEqual(posts.first?.userId, 1)
    }

    func test_decodes_user() throws {
        let data = #"[{"id":2,"name":"Alice","username":"a","email":"a@x.com"}]"#.data(using: .utf8)!
        let users = try JSONDecoder().decode([User].self, from: data)
        XCTAssertEqual(users.count, 1)
        XCTAssertEqual(users.first?.name, "Alice")
        XCTAssertEqual(users.first?.email, "a@x.com")
    }
}
