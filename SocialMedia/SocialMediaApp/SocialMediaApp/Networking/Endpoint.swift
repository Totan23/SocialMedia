//
//  Endpoint.swift
//  SocialMediaApp
//
//  Created by Jonathan Pizzurro on 10/16/25.
//

import Foundation

/// Minimal endpoint abstraction to encapsulate URL creation.
/// Prevents scattering of string-based paths across the codebase.
protocol Endpoint { var urlRequest: URLRequest { get } }

/// Endpoints used in this small app.
/// Using an enum makes it easy to add more routes while keeping them type-safe.
enum JSONPlaceholderEndpoint: Endpoint {
    case posts
    case users

    var urlRequest: URLRequest {
        let base = URL(string: "https://jsonplaceholder.typicode.com")!
        
        let path: String = {
            switch self {
            case .posts: return "/posts"
            case .users: return "/users"
            }
        }()
        
        var req = URLRequest(url: base.appendingPathComponent(path))
        req.httpMethod = "GET"
        req.cachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        return req
    }
}
