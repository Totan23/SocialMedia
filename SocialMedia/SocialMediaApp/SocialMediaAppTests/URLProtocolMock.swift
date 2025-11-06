//
//  URLProtocolMock.swift
//  SocialMediaAppTests
//
//  Created by Jonathan Pizzurro on 10/16/25.
//

import Foundation

/// Test-only URLProtocol that intercepts network requests and returns custom responses.
/// Used to stub networking in unit tests without touching real endpoints.
final class URLProtocolMock: URLProtocol {
    
    /// The static handler closure defines what response to return for each intercepted request.
    static var handler: ((URLRequest) throws -> (HTTPURLResponse, Data))?

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let handler = URLProtocolMock.handler else { return }
        do {
            let (response, data) = try handler(request)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}

/// Factory for mocked URLSession instances that use URLProtocolMock.
func makeMockedSession() -> URLSession {
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [URLProtocolMock.self]
    return URLSession(configuration: config)
}
