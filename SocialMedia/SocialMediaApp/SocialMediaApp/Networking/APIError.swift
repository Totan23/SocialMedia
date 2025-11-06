//
//  APIError.swift
//  SocialMediaApp
//
//  Created by Jonathan Pizzurro on 10/16/25.
//

import Foundation

/// Unified error type that maps network, HTTP, and decoding failures
/// to user-presentable messages. Implements LocalizedError for UI use.
enum APIError: Error, LocalizedError, Equatable {
    case invalidResponse
    case http(Int)
    case network(URLError)
    case decodingFailure
    case unknown(String)

    var errorDescription: String? {
        switch self {
        case .invalidResponse: return "Invalid server response."
        case .http(let code):  return "HTTP error (\(code))."
        case .network(let e):  return "Network error: \(e.localizedDescription)"
        case .decodingFailure: return "Failed to decode response."
        case .unknown(let s):  return "Unknown error: \(s)"
        }
    }
}
