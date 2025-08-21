//
//  NetworkManager.swift
//  Sushant_Demo
//
//  Created by Sushant Alone on 17/08/25.
//

import Foundation
import Combine

class NetworkManager: NetworkProtocol {
    static let shared = NetworkManager()
    private let session: URLSession
    private let defaultTimeout: TimeInterval = 30.0
    
    private init(session: URLSession = .shared) {
        self.session = session
    }
    
    func fetch<T: Decodable>(from endpoint: String) -> AnyPublisher<T, NetworkError> {
        return fetch(from: endpoint, timeout: defaultTimeout)
    }
    
    func fetch<T: Decodable>(from endpoint: String, timeout: TimeInterval) -> AnyPublisher<T, NetworkError> {
        guard let url = URL(string: endpoint) else {
            return Fail(error: NetworkError.invalidURL)
                .eraseToAnyPublisher()
        }
        
        var request = URLRequest(url: url)
        request.timeoutInterval = timeout
        
        return session.dataTaskPublisher(for: request)
            .timeout(.seconds(timeout), scheduler: DispatchQueue.global())
            .retry(2)
            .map(\.data)
            .decode(type: T.self, decoder: JSONDecoder())
            .mapError { error -> NetworkError in
                if error is DecodingError {
                    return .decodingError
                } else if error is URLError {
                    let urlError = error as! URLError
                    switch urlError.code {
                    case .timedOut:
                        return .serverError("Request timed out")
                    case .notConnectedToInternet:
                        return .serverError("No internet connection")
                    default:
                        return .networkError(error)
                    }
                } else {
                    return .networkError(error)
                }
            }
            .eraseToAnyPublisher()
    }
} 