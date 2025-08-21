import Foundation

struct PortfolioAPIRouter: APIRouter {
    let baseURL = "https://35dee773a9ec441e9f38d5fc249406ce.api.mockbin.io/"
    let endpoint: String
    let method: HTTPMethod
    let headers: [String: String]?
    
    init(endpoint: String = "", method: HTTPMethod = .GET, headers: [String: String]? = nil) {
        self.endpoint = endpoint
        self.method = method
        self.headers = headers
    }
    
    static func fetchPortfolio() -> PortfolioAPIRouter {
        return PortfolioAPIRouter()
    }
    
    // Computed property to get the full URL
    var fullURL: String {
        return baseURL + endpoint
    }
} 