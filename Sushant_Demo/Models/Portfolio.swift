//
//  Portfolio.swift
//  Sushant_Demo
//
//  Created by Sushant Alone on 17/08/25.
//

import Foundation

struct PortfolioResponse: Codable {
    let data: PortfolioData
}

struct PortfolioData: Codable {
    let userHolding: [Holding]
}

struct Portfolio: Codable {
    let holdings: [Holding]
    
    var currentValue: Double {
        holdings.reduce(0) { $0 + $1.currentValue }
    }
    
    var totalInvestment: Double {
        holdings.reduce(0) { $0 + $1.totalInvestment }
    }
    
    var totalPnl: Double {
        holdings.reduce(0) { $0 + $1.totalPnl }
    }
    
    var totalPnlPercentage: Double {
        guard totalInvestment > 0 else { return 0 }
        return (totalPnl / totalInvestment) * 100
    }
    
    var todayPnl: Double {
        holdings.reduce(0) { $0 + $1.todayPnl }
    }
    
    init(holdings: [Holding]) {
        self.holdings = holdings
    }
    
    init(from response: PortfolioResponse) {
        self.holdings = response.data.userHolding
    }
}

// MARK: - Portfolio Summary for Combine Publishers
struct PortfolioSummary {
    let currentValue: Double
    let totalInvestment: Double
    let totalPnl: Double
    let totalPnlPercentage: Double
    let todayPnl: Double
} 