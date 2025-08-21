//
//  Holding.swift
//  Sushant_Demo
//
//  Created by Sushant Alone on 17/08/25.
//

import Foundation

struct Holding: Codable {
    let symbol: String
    let quantity: Int
    let ltp: Double
    let avgPrice: Double
    let close: Double
    
    var currentValue: Double {
        return ltp * Double(quantity)
    }
    
    var totalInvestment: Double {
        return avgPrice * Double(quantity)
    }
    
    var totalPnl: Double {
        return currentValue - totalInvestment
    }
    
    var todayPnl: Double {
        return (close - ltp) * Double(quantity)
    }
    
    var pnlPercentage: Double {
        guard totalInvestment > 0 else { return 0 }
        return (totalPnl / totalInvestment) * 100
    }
} 