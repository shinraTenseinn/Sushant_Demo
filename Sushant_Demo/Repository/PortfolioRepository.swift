import Foundation
import Combine

protocol PortfolioRepositoryProtocol {
    func fetchPortfolio() -> AnyPublisher<Portfolio, NetworkError>
}

class PortfolioRepository: PortfolioRepositoryProtocol {
    private let networkManager: NetworkProtocol
    
    init(networkManager: NetworkProtocol = NetworkManager.shared) {
        self.networkManager = networkManager
    }
    
    func fetchPortfolio() -> AnyPublisher<Portfolio, NetworkError> {
        let router = PortfolioAPIRouter.fetchPortfolio()
        let endpoint = router.fullURL
        
        return networkManager.fetch(from: endpoint)
            .map { (response: PortfolioResponse) in
                Portfolio(from: response)
            }
            .eraseToAnyPublisher()
    }
} 