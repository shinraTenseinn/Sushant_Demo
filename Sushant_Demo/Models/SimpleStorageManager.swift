//
//  SimpleStorageManager.swift
//  Sushant_Demo
//
//  Created by Sushant Alone on 17/08/25.
//

import Foundation
import Combine

protocol StorageManagerProtocol {
    var portfolioPublisher: AnyPublisher<Portfolio?, Never> { get }
    var lastUpdatedPublisher: AnyPublisher<Date?, Never> { get }
    
    func savePortfolio(_ portfolio: Portfolio)
    func loadPortfolio() -> Portfolio?
    func clearCache()
    func getLastUpdated() -> Date?
}

class SimpleStorageManager: StorageManagerProtocol {
    private let portfolioSubject = CurrentValueSubject<Portfolio?, Never>(nil)
    private let lastUpdatedSubject = CurrentValueSubject<Date?, Never>(nil)
    
    var portfolioPublisher: AnyPublisher<Portfolio?, Never> {
        portfolioSubject.eraseToAnyPublisher()
    }
    
    var lastUpdatedPublisher: AnyPublisher<Date?, Never> {
        lastUpdatedSubject.eraseToAnyPublisher()
    }
    
    init() {
        // Load initial data from UserDefaults
        if let portfolio = loadFromUserDefaults() {
            portfolioSubject.send(portfolio)
        }
        if let lastUpdated = UserDefaults.standard.object(forKey: "lastUpdated") as? Date {
            lastUpdatedSubject.send(lastUpdated)
        }
    }
    
    func savePortfolio(_ portfolio: Portfolio) {
        portfolioSubject.send(portfolio)
        lastUpdatedSubject.send(Date())
        
        // Also save to UserDefaults for persistence
        saveToUserDefaults(portfolio)
    }
    
    func loadPortfolio() -> Portfolio? {
        // First try memory cache
        if let portfolio = portfolioSubject.value {
            return portfolio
        }
        
        // Fall back to UserDefaults
        return loadFromUserDefaults()
    }
    
    func clearCache() {
        portfolioSubject.send(nil)
        lastUpdatedSubject.send(nil)
        
        // Clear UserDefaults
        UserDefaults.standard.removeObject(forKey: "cachedPortfolio")
        UserDefaults.standard.removeObject(forKey: "lastUpdated")
    }
    
    func getLastUpdated() -> Date? {
        return lastUpdatedSubject.value ?? UserDefaults.standard.object(forKey: "lastUpdated") as? Date
    }
    
    private func saveToUserDefaults(_ portfolio: Portfolio) {
        let encoder = JSONEncoder()
        if let data = try? encoder.encode(portfolio) {
            UserDefaults.standard.set(data, forKey: "cachedPortfolio")
            UserDefaults.standard.set(lastUpdatedSubject.value, forKey: "lastUpdated")
        }
    }
    
    private func loadFromUserDefaults() -> Portfolio? {
        guard let data = UserDefaults.standard.data(forKey: "cachedPortfolio") else {
            return nil
        }
        
        let decoder = JSONDecoder()
        return try? decoder.decode(Portfolio.self, from: data)
    }
}
