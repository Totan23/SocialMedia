//
//  NetworkClient.swift
//  SocialMediaApp
//
//  Created by Jonathan Pizzurro on 10/16/25.
//

import Foundation

/// NetworkClient defines a minimal abstraction for performing async HTTP requests.
protocol NetworkClient {
    /// Performs a request and returns raw `Data`.
    func request(_ endpoint: Endpoint) async -> Result<Data, APIError>
    /// Performs a request and decodes the response to a given `Decodable` type.
    func request<T: Decodable>(_ endpoint: Endpoint, as type: T.Type) async -> Result<T, APIError>
}

/// Concrete implementation of NetworkClient backed by URLSession.
/// It provides async/await support and consistent error mapping.
final class URLSessionNetworkClient: NetworkClient {
    private let session: URLSession
    private let decoder: JSONDecoder

    /// Dependency injection-friendly initializer.
    /// You can pass a custom session or decoder (e.g., for unit tests).
    init(session: URLSession = .shared, decoder: JSONDecoder = .init()) {
        self.session = session
        self.decoder = decoder
    }
    
    /// Executes a request and returns raw Data, handling HTTP and network-level errors.
    func request(_ endpoint: Endpoint) async -> Result<Data, APIError> {
        do {
            let (data, response) = try await session.data(for: endpoint.urlRequest)
            guard let http = response as? HTTPURLResponse else { return .failure(.invalidResponse) }
            guard 200..<300 ~= http.statusCode else { return .failure(.http(http.statusCode)) }
            return .success(data)
        } catch let e as URLError {
            return .failure(.network(e))
        } catch {
            return .failure(.unknown(error.localizedDescription))
        }
    }

    /// Executes a request and decodes the response body to a concrete Decodable type.
    /// Keeps decoding isolated here for testability and consistent error handling.
    func request<T: Decodable>(_ endpoint: Endpoint, as type: T.Type) async -> Result<T, APIError> {
        switch await request(endpoint) {
        case .success(let data):
            do { return .success(try decoder.decode(T.self, from: data)) }
            catch { return .failure(.decodingFailure) }
        case .failure(let err):
            return .failure(err)
        }
    }
}
