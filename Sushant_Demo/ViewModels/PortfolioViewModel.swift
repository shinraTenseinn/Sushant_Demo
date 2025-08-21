//
//  PortfolioViewModel.swift
//  Sushant_Demo
//
//  Created by Sushant Alone on 17/08/25.
//

import Foundation
import UIKit
import Combine

protocol PortfolioViewModelProtocol {
    var holdings: [Holding] { get }
    var portfolio: Portfolio? { get }
    var isLoading: Bool { get }
    var errorMessage: String? { get }
    
    // Combine publishers
    var portfolioPublisher: AnyPublisher<Portfolio, Never> { get }
    var loadingPublisher: AnyPublisher<Bool, Never> { get }
    var errorPublisher: AnyPublisher<String?, Never> { get }
    var filteredHoldingsPublisher: AnyPublisher<[Holding], Never> { get }
    var totalValuePublisher: AnyPublisher<Double, Never> { get }
    var totalPnlPublisher: AnyPublisher<Double, Never> { get }
    
    func fetchPortfolio()
    func refreshPortfolio()
    func getHolding(at index: Int) -> Holding?
    func getHoldingCount() -> Int
    func updateSelectedSegment(_ segment: Int)
    func updateSearchText(_ text: String)
}

class PortfolioViewModel: PortfolioViewModelProtocol {
    private let repository: PortfolioRepositoryProtocol
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Published Properties
    @Published private(set) var holdings: [Holding] = []
    @Published private(set) var portfolio: Portfolio?
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var errorMessage: String?
    @Published var searchText: String = ""
    @Published var selectedSegment: Int = 0
    
    // MARK: - Combine Publishers
    var portfolioPublisher: AnyPublisher<Portfolio, Never> {
        $portfolio
            .compactMap { $0 }
            .eraseToAnyPublisher()
    }
    
    var loadingPublisher: AnyPublisher<Bool, Never> {
        $isLoading.eraseToAnyPublisher()
    }
    
    var errorPublisher: AnyPublisher<String?, Never> {
        $errorMessage.eraseToAnyPublisher()
    }
    
    var filteredHoldingsPublisher: AnyPublisher<[Holding], Never> {
        Publishers.CombineLatest3($portfolio, $searchText, $selectedSegment)
            .map { portfolio, searchText, selectedSegment in
                guard let portfolio = portfolio else { return [] }
                
                var filteredHoldings = portfolio.holdings
                
                // Apply search filter
                if !searchText.isEmpty {
                    filteredHoldings = filteredHoldings.filter { holding in
                        holding.symbol.localizedCaseInsensitiveContains(searchText)
                    }
                }
                
                // Apply segment filter
                switch selectedSegment {
                case 1: // Gainers
                    filteredHoldings = filteredHoldings.filter { $0.totalPnl > 0 }
                case 2: // Losers
                    filteredHoldings = filteredHoldings.filter { $0.totalPnl < 0 }
                default: // All
                    break
                }
                
                return filteredHoldings
            }
            .eraseToAnyPublisher()
    }
    
    var totalValuePublisher: AnyPublisher<Double, Never> {
        $portfolio
            .compactMap { $0 }
            .map { $0.currentValue }
            .eraseToAnyPublisher()
    }
    
    var totalPnlPublisher: AnyPublisher<Double, Never> {
        $portfolio
            .compactMap { $0 }
            .map { $0.totalPnl }
            .eraseToAnyPublisher()
    }
    
    // Additional publishers for enhanced functionality
    var holdingsCountPublisher: AnyPublisher<Int, Never> {
        $portfolio
            .compactMap { $0 }
            .map { $0.holdings.count }
            .eraseToAnyPublisher()
    }
    
    var searchResultsCountPublisher: AnyPublisher<Int, Never> {
        filteredHoldingsPublisher
            .map { $0.count }
            .eraseToAnyPublisher()
    }
    
    var portfolioSummaryPublisher: AnyPublisher<PortfolioSummary, Never> {
        $portfolio
            .compactMap { $0 }
            .map { portfolio in
                PortfolioSummary(
                    currentValue: portfolio.currentValue,
                    totalInvestment: portfolio.totalInvestment,
                    totalPnl: portfolio.totalPnl,
                    totalPnlPercentage: portfolio.totalPnlPercentage,
                    todayPnl: portfolio.todayPnl
                )
            }
            .eraseToAnyPublisher()
    }
    
    init(repository: PortfolioRepositoryProtocol = PortfolioRepository()) {
        self.repository = repository
        setupBindings()
    }
    
    private func setupBindings() {
        // All bindings are now handled through Combine publishers
        // No legacy callback setup needed
    }
    
    func fetchPortfolio() {
        isLoading = true
        errorMessage = nil
        
        repository.fetchPortfolio()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] portfolio in
                    self?.portfolio = portfolio
                    self?.holdings = portfolio.holdings
                }
            )
            .store(in: &cancellables)
    }
    
    func refreshPortfolio() {
        isLoading = true
        errorMessage = nil
        
        repository.fetchPortfolio()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] portfolio in
                    self?.portfolio = portfolio
                    self?.holdings = portfolio.holdings
                }
            )
            .store(in: &cancellables)
    }
    
    func getHolding(at index: Int) -> Holding? {
        guard index >= 0 && index < holdings.count else { return nil }
        return holdings[index]
    }
    
    func getHoldingCount() -> Int {
        return holdings.count
    }
    
    func updateSelectedSegment(_ segment: Int) {
        selectedSegment = segment
    }
    
    func updateSearchText(_ text: String) {
        searchText = text
    }
} 