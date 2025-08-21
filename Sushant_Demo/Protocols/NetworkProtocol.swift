//
//  NetworkProtocol.swift
//  Sushant_Demo
//
//  Created by Sushant Alone on 17/08/25.
//

import Foundation
import Combine

enum NetworkError: Error {
    case invalidURL
    case noData
    case decodingError
    case serverError(String)
    case networkError(Error)
}

protocol NetworkProtocol {
    func fetch<T: Decodable>(from endpoint: String) -> AnyPublisher<T, NetworkError>
    func fetch<T: Decodable>(from endpoint: String, timeout: TimeInterval) -> AnyPublisher<T, NetworkError>
}

protocol APIRouter {
    var baseURL: String { get }
    var endpoint: String { get }
    var method: HTTPMethod { get }
    var headers: [String: String]? { get }
}

enum HTTPMethod: String {
    case GET = "GET"
    case POST = "POST"
    case PUT = "PUT"
    case DELETE = "DELETE"
} 