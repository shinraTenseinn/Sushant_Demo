//
//  PortfolioViewModelTests.swift
//  Sushant_Demo
//
//  Created by Sushant Alone on 17/08/25.
//

import XCTest
import Combine
@testable import Sushant_Demo

class PortfolioViewModelTests: XCTestCase {
    
    var viewModel: PortfolioViewModel!
    var mockRepository: MockPortfolioRepository!
    private var cancellables = Set<AnyCancellable>()
    
    override func setUp() {
        super.setUp()
        mockRepository = MockPortfolioRepository()
        viewModel = PortfolioViewModel(repository: mockRepository)
    }
    
    override func tearDown() {
        cancellables.removeAll()
        viewModel = nil
        mockRepository = nil
        super.tearDown()
    }
    
    func testInitialState() {
        XCTAssertEqual(viewModel.holdings.count, 0)
        XCTAssertNil(viewModel.portfolio)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.errorMessage)
    }
    
    func testFetchPortfolioSuccess() {
        let expectation = XCTestExpectation(description: "Portfolio fetched successfully")
        let mockHoldings = [
            Holding(symbol: "AAPL", quantity: 10, ltp: 150.0, avgPrice: 140.0, close: 148.0),
            Holding(symbol: "GOOGL", quantity: 5, ltp: 2800.0, avgPrice: 2750.0, close: 2790.0)
        ]
        let mockPortfolio = Portfolio(holdings: mockHoldings)
        
        mockRepository.mockResult = .success(mockPortfolio)
        
        viewModel.portfolioPublisher
            .sink { portfolio in
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.fetchPortfolio()
        
        wait(for: [expectation], timeout: 1.0)
        XCTAssertEqual(viewModel.holdings.count, 2)
        XCTAssertNotNil(viewModel.portfolio)
        XCTAssertEqual(viewModel.holdings[0].symbol, "AAPL")
        XCTAssertEqual(viewModel.holdings[1].symbol, "GOOGL")
    }
    
    func testFetchPortfolioFailure() {
        let expectation = XCTestExpectation(description: "Portfolio fetch failed")
        let mockError = NetworkError.serverError("Server error")
        
        mockRepository.mockResult = .failure(mockError)
        
        viewModel.errorPublisher
            .compactMap { $0 }
            .sink { errorMessage in
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.fetchPortfolio()
        
        wait(for: [expectation], timeout: 1.0)
        XCTAssertEqual(viewModel.holdings.count, 0)
        XCTAssertNil(viewModel.portfolio)
        XCTAssertNotNil(viewModel.errorMessage)
    }
    
    func testGetHoldingAtIndex() {
        let mockHoldings = [
            Holding(symbol: "AAPL", quantity: 10, ltp: 150.0, avgPrice: 140.0, close: 148.0),
            Holding(symbol: "GOOGL", quantity: 5, ltp: 2800.0, avgPrice: 2750.0, close: 2790.0)
        ]
        let mockPortfolio = Portfolio(holdings: mockHoldings)
        
        mockRepository.mockResult = .success(mockPortfolio)
        
        let expectation = XCTestExpectation(description: "Portfolio fetched")
        viewModel.portfolioPublisher
            .sink { portfolio in
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.fetchPortfolio()
        wait(for: [expectation], timeout: 1.0)
        
        XCTAssertEqual(viewModel.getHolding(at: 0)?.symbol, "AAPL")
        XCTAssertEqual(viewModel.getHolding(at: 1)?.symbol, "GOOGL")
        XCTAssertNil(viewModel.getHolding(at: 2))
        XCTAssertNil(viewModel.getHolding(at: -1))
    }
    
    func testGetHoldingCount() {
        let mockHoldings = [
            Holding(symbol: "AAPL", quantity: 10, ltp: 150.0, avgPrice: 140.0, close: 148.0)
        ]
        let mockPortfolio = Portfolio(holdings: mockHoldings)
        
        mockRepository.mockResult = .success(mockPortfolio)
        
        let expectation = XCTestExpectation(description: "Portfolio fetched")
        viewModel.portfolioPublisher
            .sink { portfolio in
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.fetchPortfolio()
        
        wait(for: [expectation], timeout: 1.0)
        XCTAssertEqual(viewModel.getHoldingCount(), 1)
    }
    
    func testHoldingCalculations() {
        let holding = Holding(symbol: "TEST", quantity: 100, ltp: 110.0, avgPrice: 100.0, close: 105.0)
        
        XCTAssertEqual(holding.currentValue, 11000.0)
        XCTAssertEqual(holding.totalInvestment, 10000.0)
        XCTAssertEqual(holding.totalPnl, 1000.0)
        XCTAssertEqual(holding.todayPnl, -500.0)
        XCTAssertEqual(holding.pnlPercentage, 10.0)
    }
    
    func testCombinePublishers() {
        let mockHoldings = [
            Holding(symbol: "AAPL", quantity: 10, ltp: 150.0, avgPrice: 140.0, close: 148.0),
            Holding(symbol: "GOOGL", quantity: 5, ltp: 2800.0, avgPrice: 2750.0, close: 2790.0)
        ]
        let mockPortfolio = Portfolio(holdings: mockHoldings)
        
        mockRepository.mockResult = .success(mockPortfolio)
        
        let portfolioExpectation = XCTestExpectation(description: "Portfolio publisher")
        let loadingExpectation = XCTestExpectation(description: "Loading publisher")
        let errorExpectation = XCTestExpectation(description: "Error publisher")
        
        viewModel.portfolioPublisher
            .sink { portfolio in
                XCTAssertEqual(portfolio.holdings.count, 2)
                portfolioExpectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.loadingPublisher
            .sink { isLoading in
                if !isLoading {
                    loadingExpectation.fulfill()
                }
            }
            .store(in: &cancellables)
        
        viewModel.errorPublisher
            .sink { errorMessage in
                XCTAssertNil(errorMessage)
                errorExpectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.fetchPortfolio()
        
        wait(for: [portfolioExpectation, loadingExpectation, errorExpectation], timeout: 1.0)
    }
    
    func testFilteredHoldingsPublisher() {
        let mockHoldings = [
            Holding(symbol: "AAPL", quantity: 10, ltp: 150.0, avgPrice: 140.0, close: 148.0),
            Holding(symbol: "GOOGL", quantity: 5, ltp: 2800.0, avgPrice: 2750.0, close: 2790.0),
            Holding(symbol: "MSFT", quantity: 8, ltp: 280.0, avgPrice: 300.0, close: 275.0)
        ]
        let mockPortfolio = Portfolio(holdings: mockHoldings)
        
        mockRepository.mockResult = .success(mockPortfolio)
        
        let expectation = XCTestExpectation(description: "Filtered holdings")
        var receivedHoldings: [Holding] = []
        
        viewModel.filteredHoldingsPublisher
            .sink { holdings in
                receivedHoldings = holdings
                if !holdings.isEmpty {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)
        
        viewModel.fetchPortfolio()
        
        wait(for: [expectation], timeout: 1.0)
        
        // Test segment filtering
        viewModel.updateSelectedSegment(1) // Gainers
        XCTAssertEqual(receivedHoldings.count, 2) // AAPL and GOOGL
        
        viewModel.updateSelectedSegment(2) // Losers
        XCTAssertEqual(receivedHoldings.count, 1) // MSFT only
        
        viewModel.updateSelectedSegment(0) // All
        XCTAssertEqual(receivedHoldings.count, 3) // All holdings
    }
    
    // Moved from PortfolioSummaryViewTests: these belong to the ViewModel layer
    func testHoldingsCountPublisher() {
        let expectation = XCTestExpectation(description: "Holdings count updated")
        let mockHoldings = [
            Holding(symbol: "AAPL", quantity: 10, ltp: 150.0, avgPrice: 140.0, close: 148.0),
            Holding(symbol: "GOOGL", quantity: 5, ltp: 2800.0, avgPrice: 2750.0, close: 2790.0)
        ]
        let mockPortfolio = Portfolio(holdings: mockHoldings)
        
        mockRepository.mockResult = .success(mockPortfolio)
        
        viewModel.holdingsCountPublisher
            .sink { count in
                if count == 2 {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)
        
        viewModel.fetchPortfolio()
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    func testSearchResultsCountPublisher() {
        let expectation = XCTestExpectation(description: "Search results count updated")
        let mockHoldings = [
            Holding(symbol: "AAPL", quantity: 10, ltp: 150.0, avgPrice: 140.0, close: 148.0),
            Holding(symbol: "GOOGL", quantity: 5, ltp: 2800.0, avgPrice: 2750.0, close: 2790.0)
        ]
        let mockPortfolio = Portfolio(holdings: mockHoldings)
        
        mockRepository.mockResult = .success(mockPortfolio)
        
        viewModel.searchResultsCountPublisher
            .sink { count in
                if count == 1 {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)
        
        viewModel.fetchPortfolio()
        viewModel.updateSearchText("AAPL")
        
        wait(for: [expectation], timeout: 1.0)
    }
}

class HoldingModelTests: XCTestCase {
    
    func testHoldingCalculationsWithPositivePnl() {
        let holding = Holding(symbol: "PROFIT", quantity: 50, ltp: 120.0, avgPrice: 100.0, close: 125.0)
        
        XCTAssertEqual(holding.currentValue, 6000.0)
        XCTAssertEqual(holding.totalInvestment, 5000.0)
        XCTAssertEqual(holding.totalPnl, 1000.0)
        XCTAssertEqual(holding.todayPnl, 250.0)
        XCTAssertEqual(holding.pnlPercentage, 20.0)
    }
    
    func testHoldingCalculationsWithNegativePnl() {
        let holding = Holding(symbol: "LOSS", quantity: 200, ltp: 80.0, avgPrice: 100.0, close: 75.0)
        
        XCTAssertEqual(holding.currentValue, 16000.0)
        XCTAssertEqual(holding.totalInvestment, 20000.0)
        XCTAssertEqual(holding.totalPnl, -4000.0)
        XCTAssertEqual(holding.todayPnl, -1000.0)
        XCTAssertEqual(holding.pnlPercentage, -20.0)
    }
    
    func testHoldingCalculationsWithZeroQuantity() {
        let holding = Holding(symbol: "ZERO", quantity: 0, ltp: 100.0, avgPrice: 100.0, close: 100.0)
        
        XCTAssertEqual(holding.currentValue, 0.0)
        XCTAssertEqual(holding.totalInvestment, 0.0)
        XCTAssertEqual(holding.totalPnl, 0.0)
        XCTAssertEqual(holding.todayPnl, 0.0)
        XCTAssertEqual(holding.pnlPercentage, 0.0)
    }
    
    func testHoldingCalculationsWithDecimalPrices() {
        let holding = Holding(symbol: "DECIMAL", quantity: 75, ltp: 45.67, avgPrice: 42.50, close: 46.20)
        
        XCTAssertEqual(holding.currentValue, 3425.25)
        XCTAssertEqual(holding.totalInvestment, 3187.50)
        XCTAssertEqual(holding.totalPnl, 237.75)
        XCTAssertEqual(holding.todayPnl, 39.750000000000085)
        XCTAssertEqual(holding.pnlPercentage, 7.46, accuracy: 0.01)
    }
    
    func testHoldingCalculationsWithLargeNumbers() {
        let holding = Holding(symbol: "LARGE", quantity: 10000, ltp: 5000.0, avgPrice: 4500.0, close: 5100.0)
        
        XCTAssertEqual(holding.currentValue, 50000000.0)
        XCTAssertEqual(holding.totalInvestment, 45000000.0)
        XCTAssertEqual(holding.totalPnl, 5000000.0)
        XCTAssertEqual(holding.todayPnl, 1000000.0)
        XCTAssertEqual(holding.pnlPercentage, 11.11, accuracy: 0.01)
    }
    
    func testHoldingCalculationsWithNegativePrices() {
        let holding = Holding(symbol: "NEGATIVE", quantity: 100, ltp: -50.0, avgPrice: -40.0, close: -45.0)
        
        XCTAssertEqual(holding.currentValue, -5000.0)
        XCTAssertEqual(holding.totalInvestment, -4000.0)
        XCTAssertEqual(holding.totalPnl, -1000.0)
        XCTAssertEqual(holding.todayPnl, 500.0)
        XCTAssertEqual(holding.pnlPercentage, 0.0)
    }
}

class PortfolioModelTests: XCTestCase {
    
    func testPortfolioCalculationsWithMultipleHoldings() {
        let holdings = [
            Holding(symbol: "STOCK1", quantity: 100, ltp: 110.0, avgPrice: 100.0, close: 105.0),
            Holding(symbol: "STOCK2", quantity: 50, ltp: 200.0, avgPrice: 180.0, close: 210.0),
            Holding(symbol: "STOCK3", quantity: 75, ltp: 90.0, avgPrice: 100.0, close: 85.0)
        ]
        let portfolio = Portfolio(holdings: holdings)
        
        let expectedCurrentValue = 100 * 110.0 + 50 * 200.0 + 75 * 90.0
        let expectedTotalInvestment = 100 * 100.0 + 50 * 180.0 + 75 * 100.0
        let expectedTotalPnl = expectedCurrentValue - expectedTotalInvestment
        let todayPnl1 = (105.0 - 110.0) * 100
        let todayPnl2 = (210.0 - 200.0) * 50
        let todayPnl3 = (85.0 - 90.0) * 75
        let expectedTodayPnl = todayPnl1 + todayPnl2 + todayPnl3
        let expectedPnlPercentage = (expectedTotalPnl / expectedTotalInvestment) * 100
        
        XCTAssertEqual(portfolio.currentValue, expectedCurrentValue)
        XCTAssertEqual(portfolio.totalInvestment, expectedTotalInvestment)
        XCTAssertEqual(portfolio.totalPnl, expectedTotalPnl)
        XCTAssertEqual(portfolio.todayPnl, expectedTodayPnl)
        XCTAssertEqual(portfolio.totalPnlPercentage, expectedPnlPercentage, accuracy: 0.01)
    }
    
    func testPortfolioCalculationsWithEmptyHoldings() {
        let portfolio = Portfolio(holdings: [])
        
        XCTAssertEqual(portfolio.currentValue, 0.0)
        XCTAssertEqual(portfolio.totalInvestment, 0.0)
        XCTAssertEqual(portfolio.totalPnl, 0.0)
        XCTAssertEqual(portfolio.todayPnl, 0.0)
        XCTAssertEqual(portfolio.totalPnlPercentage, 0.0)
    }
    
    func testPortfolioCalculationsWithSingleHolding() {
        let holdings = [Holding(symbol: "SINGLE", quantity: 1000, ltp: 150.0, avgPrice: 120.0, close: 160.0)]
        let portfolio = Portfolio(holdings: holdings)
        
        XCTAssertEqual(portfolio.currentValue, 150000.0)
        XCTAssertEqual(portfolio.totalInvestment, 120000.0)
        XCTAssertEqual(portfolio.totalPnl, 30000.0)
        XCTAssertEqual(portfolio.todayPnl, 10000.0)
        XCTAssertEqual(portfolio.totalPnlPercentage, 25.0)
    }
    
    func testPortfolioCalculationsWithMixedPnl() {
        let holdings = [
            Holding(symbol: "PROFIT", quantity: 100, ltp: 120.0, avgPrice: 100.0, close: 125.0),
            Holding(symbol: "LOSS", quantity: 200, ltp: 80.0, avgPrice: 100.0, close: 75.0),
            Holding(symbol: "BREAKEVEN", quantity: 50, ltp: 100.0, avgPrice: 100.0, close: 100.0)
        ]
        let portfolio = Portfolio(holdings: holdings)
        
        let expectedCurrentValue = 100 * 120.0 + 200 * 80.0 + 50 * 100.0
        let expectedTotalInvestment = 100 * 100.0 + 200 * 100.0 + 50 * 100.0
        let expectedTotalPnl = expectedCurrentValue - expectedTotalInvestment
        let todayPnl1 = (125.0 - 120.0) * 100
        let todayPnl2 = (75.0 - 80.0) * 200
        let todayPnl3 = (100.0 - 100.0) * 50
        let expectedTodayPnl = todayPnl1 + todayPnl2 + todayPnl3
        let expectedPnlPercentage = (expectedTotalPnl / expectedTotalInvestment) * 100
        
        XCTAssertEqual(portfolio.currentValue, expectedCurrentValue)
        XCTAssertEqual(portfolio.totalInvestment, expectedTotalInvestment)
        XCTAssertEqual(portfolio.totalPnl, expectedTotalPnl)
        XCTAssertEqual(portfolio.todayPnl, expectedTodayPnl)
        XCTAssertEqual(portfolio.totalPnlPercentage, expectedPnlPercentage, accuracy: 0.01)
    }
    
    func testPortfolioCalculationsWithZeroInvestment() {
        let holdings = [
            Holding(symbol: "FREE", quantity: 100, ltp: 50.0, avgPrice: 0.0, close: 55.0)
        ]
        let portfolio = Portfolio(holdings: holdings)
        
        XCTAssertEqual(portfolio.currentValue, 5000.0)
        XCTAssertEqual(portfolio.totalInvestment, 0.0)
        XCTAssertEqual(portfolio.totalPnl, 5000.0)
        XCTAssertEqual(portfolio.todayPnl, 500.0)
        XCTAssertEqual(portfolio.totalPnlPercentage, 0.0)
    }
    
    func testPortfolioCalculationsWithLargeNumbers() {
        let holdings = [
            Holding(symbol: "MEGA1", quantity: 100000, ltp: 1000.0, avgPrice: 900.0, close: 1100.0),
            Holding(symbol: "MEGA2", quantity: 50000, ltp: 2000.0, avgPrice: 1800.0, close: 2100.0)
        ]
        let portfolio = Portfolio(holdings: holdings)
        
        let expectedCurrentValue = 100000 * 1000.0 + 50000 * 2000.0
        let expectedTotalInvestment = 100000 * 900.0 + 50000 * 1800.0
        let expectedTotalPnl = expectedCurrentValue - expectedTotalInvestment
        let todayPnl1 = (1100.0 - 1000.0) * 100000
        let todayPnl2 = (2100.0 - 2000.0) * 50000
        let expectedTodayPnl = todayPnl1 + todayPnl2
        let expectedPnlPercentage = (expectedTotalPnl / expectedTotalInvestment) * 100
        
        XCTAssertEqual(portfolio.currentValue, expectedCurrentValue)
        XCTAssertEqual(portfolio.totalInvestment, expectedTotalInvestment)
        XCTAssertEqual(portfolio.totalPnl, expectedTotalPnl)
        XCTAssertEqual(portfolio.todayPnl, expectedTodayPnl)
        XCTAssertEqual(portfolio.totalPnlPercentage, expectedPnlPercentage, accuracy: 0.01)
    }
}

class EdgeCaseTests: XCTestCase {
    
    func testHoldingWithExtremeValues() {
        let holding = Holding(symbol: "EXTREME", quantity: Int.max, ltp: Double.greatestFiniteMagnitude, avgPrice: Double.leastNormalMagnitude, close: Double.infinity)
        
        XCTAssertNotNil(holding.currentValue)
        XCTAssertNotNil(holding.totalInvestment)
        XCTAssertNotNil(holding.totalPnl)
        XCTAssertNotNil(holding.todayPnl)
        XCTAssertNotNil(holding.pnlPercentage)
    }
    
    func testPortfolioWithExtremeHoldings() {
        let holdings = [
            Holding(symbol: "EXTREME1", quantity: Int.max, ltp: 1.0, avgPrice: 1.0, close: 1.0),
            Holding(symbol: "EXTREME2", quantity: 1, ltp: Double.greatestFiniteMagnitude, avgPrice: 1.0, close: 1.0)
        ]
        
        XCTAssertNoThrow(Portfolio(holdings: holdings))
    }
    
    func testHoldingCalculationsWithPrecision() {
        let holding = Holding(symbol: "PRECISION", quantity: 1, ltp: 0.001, avgPrice: 0.001, close: 0.002)
        
        XCTAssertEqual(holding.currentValue, 0.001, accuracy: 0.000001)
        XCTAssertEqual(holding.totalInvestment, 0.001, accuracy: 0.000001)
        XCTAssertEqual(holding.totalPnl, 0.0, accuracy: 0.000001)
        XCTAssertEqual(holding.todayPnl, 0.001, accuracy: 0.000001)
        XCTAssertEqual(holding.pnlPercentage, 0.0, accuracy: 0.000001)
    }
}

class PortfolioSummaryViewTests: XCTestCase {
    
    var portfolioSummaryView: PortfolioSummaryView!
    private var cancellables = Set<AnyCancellable>()
    
    override func setUp() {
        super.setUp()
        portfolioSummaryView = PortfolioSummaryView()
    }
    
    override func tearDown() {
        portfolioSummaryView = nil
        super.tearDown()
    }
    
    func testInitialState() {
        XCTAssertFalse(portfolioSummaryView.isExpanded)
    }
    
    func testExpandCollapseFunctionality() {
        let expectation = XCTestExpectation(description: "Expand publisher triggered")
        
        portfolioSummaryView.expandPublisher
            .sink { _ in
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        portfolioSummaryView.expandButton.sendActions(for: .touchUpInside)
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    func testSetExpandedState() {
        portfolioSummaryView.setExpanded(true)
        XCTAssertTrue(portfolioSummaryView.isExpanded)
        
        portfolioSummaryView.setExpanded(false)
        XCTAssertFalse(portfolioSummaryView.isExpanded)
    }
    
    func testConfigureWithPortfolio() {
        let holdings = [
            Holding(symbol: "TEST", quantity: 100, ltp: 110.0, avgPrice: 100.0, close: 105.0)
        ]
        let portfolio = Portfolio(holdings: holdings)
        
        portfolioSummaryView.configure(with: portfolio)
        XCTAssertNotNil(portfolioSummaryView)
    }
    
    func testConfigureWithPositivePnl() {
        let holdings = [
            Holding(symbol: "PROFIT", quantity: 100, ltp: 120.0, avgPrice: 100.0, close: 125.0)
        ]
        let portfolio = Portfolio(holdings: holdings)
        
        portfolioSummaryView.configure(with: portfolio)
        XCTAssertNotNil(portfolioSummaryView)
    }
    
    func testConfigureWithNegativePnl() {
        let holdings = [
            Holding(symbol: "LOSS", quantity: 100, ltp: 80.0, avgPrice: 100.0, close: 75.0)
        ]
        let portfolio = Portfolio(holdings: holdings)
        
        portfolioSummaryView.configure(with: portfolio)
        XCTAssertNotNil(portfolioSummaryView)
    }
    
    func testConfigureWithZeroPnl() {
        let holdings = [
            Holding(symbol: "BREAKEVEN", quantity: 100, ltp: 100.0, avgPrice: 100.0, close: 100.0)
        ]
        let portfolio = Portfolio(holdings: holdings)
        
        portfolioSummaryView.configure(with: portfolio)
        XCTAssertNotNil(portfolioSummaryView)
    }
    
    func testConfigureWithEmptyPortfolio() {
        let portfolio = Portfolio(holdings: [])
        
        portfolioSummaryView.configure(with: portfolio)
        XCTAssertNotNil(portfolioSummaryView)
    }
    
    func testPortfolioSummaryViewCombineIntegration() {
        let portfolioSummaryView = PortfolioSummaryView()
        let expectation = XCTestExpectation(description: "Expand publisher")
        
        portfolioSummaryView.expandPublisher
            .sink { _ in
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        // Simulate button tap
        portfolioSummaryView.expandButton.sendActions(for: .touchUpInside)
        
        wait(for: [expectation], timeout: 1.0)
        XCTAssertTrue(portfolioSummaryView.isExpanded)
    }
    
    func testPortfolioSummaryViewExpandCollapse() {
        let portfolioSummaryView = PortfolioSummaryView()
        let expectation = XCTestExpectation(description: "Expand state changed")
        
        portfolioSummaryView.expandedStatePublisher
            .sink { isExpanded in
                if isExpanded {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)
        
        portfolioSummaryView.setExpanded(true)
        
        wait(for: [expectation], timeout: 1.0)
        XCTAssertTrue(portfolioSummaryView.isExpanded)
    }
    
    
}

class IntegrationTests: XCTestCase {
    private var cancellables = Set<AnyCancellable>()
    
    func testPortfolioViewModelWithRealCalculations() {
        let mockRepository = MockPortfolioRepository()
        let viewModel = PortfolioViewModel(repository: mockRepository)
        
        let holdings = [
            Holding(symbol: "STOCK1", quantity: 100, ltp: 110.0, avgPrice: 100.0, close: 105.0),
            Holding(symbol: "STOCK2", quantity: 50, ltp: 200.0, avgPrice: 180.0, close: 210.0)
        ]
        let portfolio = Portfolio(holdings: holdings)
        
        mockRepository.mockResult = .success(portfolio)
        
        let expectation = XCTestExpectation(description: "Portfolio fetched")
        viewModel.portfolioPublisher
            .sink { portfolio in
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.fetchPortfolio()
        
        wait(for: [expectation], timeout: 1.0)
        
        let expectedCurrentValue = 100 * 110.0 + 50 * 200.0
        let expectedTotalInvestment = 100 * 100.0 + 50 * 180.0
        let expectedTotalPnl = expectedCurrentValue - expectedTotalInvestment
        let todayPnl1 = (105.0 - 110.0) * 100
        let todayPnl2 = (210.0 - 200.0) * 50
        let expectedTodayPnl = todayPnl1 + todayPnl2
        let expectedPnlPercentage = (expectedTotalPnl / expectedTotalInvestment) * 100
        
        XCTAssertEqual(viewModel.portfolio?.currentValue, expectedCurrentValue)
        XCTAssertEqual(viewModel.portfolio?.totalInvestment, expectedTotalInvestment)
        XCTAssertEqual(viewModel.portfolio?.totalPnl, expectedTotalPnl)
        XCTAssertEqual(viewModel.portfolio?.todayPnl, expectedTodayPnl)
        
        if let totalPnlPercentage = viewModel.portfolio?.totalPnlPercentage {
            XCTAssertEqual(totalPnlPercentage, expectedPnlPercentage, accuracy: 0.01)
        } else {
            XCTFail("totalPnlPercentage should not be nil")
        }
    }
    
    func testPortfolioViewModelWithLargeDataSet() {
        let mockRepository = MockPortfolioRepository()
        let viewModel = PortfolioViewModel(repository: mockRepository)
        
        var holdings: [Holding] = []
        for i in 1...100 {
            let quantity = i * 10
            let ltp = Double(i) * 1.1
            let avgPrice = Double(i)
            let close = Double(i) * 1.05
            holdings.append(Holding(symbol: "STOCK\(i)", quantity: quantity, ltp: ltp, avgPrice: avgPrice, close: close))
        }
        
        let portfolio = Portfolio(holdings: holdings)
        mockRepository.mockResult = .success(portfolio)
        
        let expectation = XCTestExpectation(description: "Large portfolio fetched")
        viewModel.portfolioPublisher
            .sink { portfolio in
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.fetchPortfolio()
        
        wait(for: [expectation], timeout: 1.0)
        
        XCTAssertEqual(viewModel.holdings.count, 100)
        XCTAssertNotNil(viewModel.portfolio)
        
        let totalQuantity = holdings.reduce(0) { $0 + $1.quantity }
        XCTAssertGreaterThan(totalQuantity, 0)
        XCTAssertGreaterThan(viewModel.portfolio?.currentValue ?? 0, 0)
    }
}

class MockPortfolioRepository: PortfolioRepositoryProtocol {
    var mockResult: Result<Portfolio, NetworkError>?
    
    func fetchPortfolio() -> AnyPublisher<Portfolio, NetworkError> {
        if let result = mockResult {
            switch result {
            case .success(let portfolio):
                return Just(portfolio)
                    .setFailureType(to: NetworkError.self)
                    .eraseToAnyPublisher()
            case .failure(let error):
                return Fail(error: error)
                    .eraseToAnyPublisher()
            }
        } else {
            return Fail(error: NetworkError.serverError("No mock result set"))
                .eraseToAnyPublisher()
        }
    }
}

// MARK: - APIRouter Tests
class APIRouterTests: XCTestCase {
    
    func testPortfolioAPIRouterConformsToProtocol() {
        let router = PortfolioAPIRouter.fetchPortfolio()
        
        // Test protocol conformance
        XCTAssertEqual(router.baseURL, "https://35dee773a9ec441e9f38d5fc249406ce.api.mockbin.io/")
        XCTAssertEqual(router.method, .GET)
        XCTAssertNil(router.headers)
    }
    
    func testPortfolioAPIRouterFullURL() {
        let router = PortfolioAPIRouter.fetchPortfolio()
        let expectedURL = "https://35dee773a9ec441e9f38d5fc249406ce.api.mockbin.io/"
        
        XCTAssertEqual(router.fullURL, expectedURL)
    }
    
    func testPortfolioAPIRouterCustomEndpoint() {
        let router = PortfolioAPIRouter(endpoint: "custom/path", method: .POST, headers: ["Authorization": "Bearer token"])
        
        XCTAssertEqual(router.endpoint, "custom/path")
        XCTAssertEqual(router.method, .POST)
        XCTAssertEqual(router.headers?["Authorization"], "Bearer token")
        XCTAssertEqual(router.fullURL, "https://35dee773a9ec441e9f38d5fc249406ce.api.mockbin.io/custom/path")
    }
    
    func testPortfolioAPIRouterFactoryMethod() {
        let router = PortfolioAPIRouter.fetchPortfolio()
        
        XCTAssertEqual(router.endpoint, "")
        XCTAssertEqual(router.method, .GET)
        XCTAssertNil(router.headers)
        XCTAssertEqual(router.fullURL, "https://35dee773a9ec441e9f38d5fc249406ce.api.mockbin.io/")
    }
    
    // MARK: - Mocked Test Cases for APIRouter
    
    func testAPIRouterWithDifferentHTTPMethods() {
        let getRouter = PortfolioAPIRouter(endpoint: "api/data", method: .GET)
        let postRouter = PortfolioAPIRouter(endpoint: "api/create", method: .POST)
        let putRouter = PortfolioAPIRouter(endpoint: "api/update", method: .PUT)
        let deleteRouter = PortfolioAPIRouter(endpoint: "api/delete", method: .DELETE)
        
        XCTAssertEqual(getRouter.method, .GET)
        XCTAssertEqual(postRouter.method, .POST)
        XCTAssertEqual(putRouter.method, .PUT)
        XCTAssertEqual(deleteRouter.method, .DELETE)
        
        XCTAssertEqual(getRouter.fullURL, "https://35dee773a9ec441e9f38d5fc249406ce.api.mockbin.io/api/data")
        XCTAssertEqual(postRouter.fullURL, "https://35dee773a9ec441e9f38d5fc249406ce.api.mockbin.io/api/create")
        XCTAssertEqual(putRouter.fullURL, "https://35dee773a9ec441e9f38d5fc249406ce.api.mockbin.io/api/update")
        XCTAssertEqual(deleteRouter.fullURL, "https://35dee773a9ec441e9f38d5fc249406ce.api.mockbin.io/api/delete")
    }
    
    func testAPIRouterWithComplexHeaders() {
        let headers = [
            "Authorization": "Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
            "Content-Type": "application/json",
            "Accept": "application/json",
            "User-Agent": "Sushant_Demo/1.0",
            "Cache-Control": "no-cache"
        ]
        
        let router = PortfolioAPIRouter(endpoint: "api/secure", method: .POST, headers: headers)
        
        XCTAssertEqual(router.headers?.count, 5)
        XCTAssertEqual(router.headers?["Authorization"], "Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...")
        XCTAssertEqual(router.headers?["Content-Type"], "application/json")
        XCTAssertEqual(router.headers?["Accept"], "application/json")
        XCTAssertEqual(router.headers?["User-Agent"], "Sushant_Demo/1.0")
        XCTAssertEqual(router.headers?["Cache-Control"], "no-cache")
    }
    
    func testAPIRouterWithNestedEndpoints() {
        let nestedEndpoints = [
            "api/v1/portfolio",
            "api/v2/users/123/profile",
            "api/v3/transactions/456/details",
            "api/v4/reports/monthly/2024/08"
        ]
        
        for endpoint in nestedEndpoints {
            let router = PortfolioAPIRouter(endpoint: endpoint, method: .GET)
            let expectedURL = "https://35dee773a9ec441e9f38d5fc249406ce.api.mockbin.io/" + endpoint
            XCTAssertEqual(router.fullURL, expectedURL)
        }
    }
    
    func testAPIRouterWithQueryParameters() {
        let endpoints = [
            "api/search?query=portfolio&limit=10",
            "api/filter?type=gainers&date=2024-08-18",
            "api/sort?field=pnl&order=desc&page=1"
        ]
        
        for endpoint in endpoints {
            let router = PortfolioAPIRouter(endpoint: endpoint, method: .GET)
            let expectedURL = "https://35dee773a9ec441e9f38d5fc249406ce.api.mockbin.io/" + endpoint
            XCTAssertEqual(router.fullURL, expectedURL)
        }
    }
    
    func testAPIRouterWithEmptyAndNilValues() {
        let emptyEndpointRouter = PortfolioAPIRouter(endpoint: "", method: .GET)
        let nilHeadersRouter = PortfolioAPIRouter(endpoint: "api/test", method: .GET, headers: nil)
        
        XCTAssertEqual(emptyEndpointRouter.fullURL, "https://35dee773a9ec441e9f38d5fc249406ce.api.mockbin.io/")
        XCTAssertEqual(nilHeadersRouter.fullURL, "https://35dee773a9ec441e9f38d5fc249406ce.api.mockbin.io/api/test")
        XCTAssertNil(nilHeadersRouter.headers)
    }
    
    func testAPIRouterWithSpecialCharacters() {
        let specialEndpoints = [
            "api/test with spaces",
            "api/test-with-dashes",
            "api/test_with_underscores",
            "api/test.with.dots",
            "api/test+with+plus+signs"
        ]
        
        for endpoint in specialEndpoints {
            let router = PortfolioAPIRouter(endpoint: endpoint, method: .GET)
            let expectedURL = "https://35dee773a9ec441e9f38d5fc249406ce.api.mockbin.io/" + endpoint
            XCTAssertEqual(router.fullURL, expectedURL)
        }
    }
    
    func testAPIRouterWithDifferentBaseURLs() {
        // Test with custom base URL (if we had a way to inject it)
        let customBaseURL = "api.example.com/"
        let router = PortfolioAPIRouter(endpoint: customBaseURL, method: .GET)
        
        // Since baseURL is hardcoded, we test the current behavior
        XCTAssertEqual(router.baseURL, "https://35dee773a9ec441e9f38d5fc249406ce.api.mockbin.io/")
        XCTAssertEqual(router.fullURL, "https://35dee773a9ec441e9f38d5fc249406ce.api.mockbin.io/api.example.com/")
    }
    
    func testAPIRouterProtocolCompliance() {
        let router = PortfolioAPIRouter.fetchPortfolio()
        
        // Test that all required protocol properties are accessible
        let baseURL = router.baseURL
        let endpoint = router.endpoint
        let method = router.method
        
        XCTAssertFalse(baseURL.isEmpty)
        XCTAssertNotNil(endpoint)
        XCTAssertNotNil(method)
        // Headers can be nil for GET requests
    }
    
    func testAPIRouterEquality() {
        let router1 = PortfolioAPIRouter.fetchPortfolio()
        let router2 = PortfolioAPIRouter.fetchPortfolio()
        let router3 = PortfolioAPIRouter(endpoint: "custom", method: .POST)
        
        // Test that factory method creates consistent instances
        XCTAssertEqual(router1.endpoint, router2.endpoint)
        XCTAssertEqual(router1.method, router2.method)
        XCTAssertEqual(router1.baseURL, router2.baseURL)
        
        // Test that different configurations create different instances
        XCTAssertNotEqual(router1.endpoint, router3.endpoint)
        XCTAssertNotEqual(router1.method, router3.method)
    }
    
    func testAPIRouterWithMockData() {
        // Test with realistic API endpoint patterns
        let mockEndpoints = [
            ("", "https://35dee773a9ec441e9f38d5fc249406ce.api.mockbin.io/"),
            ("api/portfolio", "https://35dee773a9ec441e9f38d5fc249406ce.api.mockbin.io/api/portfolio"),
            ("api/portfolio/holdings", "https://35dee773a9ec441e9f38d5fc249406ce.api.mockbin.io/api/portfolio/holdings"),
            ("api/portfolio/holdings/123", "https://35dee773a9ec441e9f38d5fc249406ce.api.mockbin.io/api/portfolio/holdings/123")
        ]
        
        for (endpoint, expectedURL) in mockEndpoints {
            let router = PortfolioAPIRouter(endpoint: endpoint, method: .GET)
            XCTAssertEqual(router.fullURL, expectedURL, "Failed for endpoint: \(endpoint)")
        }
    }
}

// MARK: - Network Protocol Tests
class NetworkProtocolTests: XCTestCase {
    
    func testNetworkErrorCases() {
        // Test all NetworkError cases
        let invalidURLError = NetworkError.invalidURL
        let noDataError = NetworkError.noData
        let decodingError = NetworkError.decodingError
        let serverError = NetworkError.serverError("Test server error")
        let networkError = NetworkError.networkError(NSError(domain: "Test", code: 0, userInfo: nil))
        
        XCTAssertNotNil(invalidURLError)
        XCTAssertNotNil(noDataError)
        XCTAssertNotNil(decodingError)
        XCTAssertNotNil(serverError)
        XCTAssertNotNil(networkError)
    }
    
    func testHTTPMethodCases() {
        XCTAssertEqual(HTTPMethod.GET.rawValue, "GET")
        XCTAssertEqual(HTTPMethod.POST.rawValue, "POST")
        XCTAssertEqual(HTTPMethod.PUT.rawValue, "PUT")
        XCTAssertEqual(HTTPMethod.DELETE.rawValue, "DELETE")
    }
}

// MARK: - Repository Integration Tests
class RepositoryIntegrationTests: XCTestCase {
    
    var repository: PortfolioRepository!
    var mockNetworkManager: MockNetworkManager!
    private var cancellables = Set<AnyCancellable>()
    
    override func setUp() {
        super.setUp()
        mockNetworkManager = MockNetworkManager()
        repository = PortfolioRepository(networkManager: mockNetworkManager)
    }
    
    override func tearDown() {
        cancellables.removeAll()
        repository = nil
        mockNetworkManager = nil
        super.tearDown()
    }
    
    func testRepositoryUsesAPIRouter() {
        let expectation = XCTestExpectation(description: "Repository fetch completed")
        
        mockNetworkManager.mockResult = .success(PortfolioResponse(data: PortfolioData(userHolding: [])))
        
        repository.fetchPortfolio()
            .sink(
                receiveCompletion: { completion in
                    if case .finished = completion {
                        expectation.fulfill()
                    }
                },
                receiveValue: { _ in }
            )
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 1.0)
        
        // Verify that the network manager was called with the correct endpoint
        XCTAssertTrue(mockNetworkManager.fetchCalled)
        XCTAssertEqual(mockNetworkManager.lastEndpoint, "https://35dee773a9ec441e9f38d5fc249406ce.api.mockbin.io/")
    }
}

// MARK: - Mock Network Manager
class MockNetworkManager: NetworkProtocol {
    var mockResult: Result<PortfolioResponse, NetworkError>?
    var fetchCalled = false
    var lastEndpoint: String?
    var lastTimeout: TimeInterval?
    
    // Mock configuration
    var shouldUseRouter: Bool = true
    var mockDelay: TimeInterval = 0.1
    var mockError: NetworkError = .serverError("Mock error")
    
    func fetch<T: Decodable>(from endpoint: String) -> AnyPublisher<T, NetworkError> {
        return fetch(from: endpoint, timeout: 30.0)
    }
    
    func fetch<T: Decodable>(from endpoint: String, timeout: TimeInterval) -> AnyPublisher<T, NetworkError> {
        fetchCalled = true
        lastEndpoint = endpoint
        lastTimeout = timeout
        
        // Simulate network delay
        return Future<T, NetworkError> { promise in
            DispatchQueue.global().asyncAfter(deadline: .now() + self.mockDelay) {
                if let mockResult = self.mockResult {
                    switch mockResult {
                    case .success(let portfolioResponse):
                        if let typedResponse = portfolioResponse as? T {
                            promise(.success(typedResponse))
                        } else {
                            promise(.failure(.decodingError))
                        }
                    case .failure(let error):
                        promise(.failure(error))
                    }
                } else {
                    // Use default mock behavior
                    promise(.failure(self.mockError))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    // Mock factory methods
    static func mockSuccess() -> MockNetworkManager {
        let manager = MockNetworkManager()
        manager.mockResult = .success(PortfolioResponse(data: PortfolioData(userHolding: [])))
        manager.mockDelay = 0.1
        return manager
    }
    
    static func mockFailure(error: NetworkError = .serverError("Mock failure")) -> MockNetworkManager {
        let manager = MockNetworkManager()
        manager.mockResult = .failure(error)
        manager.mockDelay = 0.1
        return manager
    }
    
    static func mockSlowResponse(delay: TimeInterval = 2.0) -> MockNetworkManager {
        let manager = MockNetworkManager()
        manager.mockResult = .success(PortfolioResponse(data: PortfolioData(userHolding: [])))
        manager.mockDelay = delay
        return manager
    }
    
    static func mockNetworkTimeout() -> MockNetworkManager {
        let manager = MockNetworkManager()
        manager.mockResult = .failure(.serverError("Request timed out"))
        manager.mockDelay = 5.0
        return manager
    }
}

// MARK: - Mock APIRouter
class MockAPIRouter: APIRouter {
    let baseURL: String
    let endpoint: String
    let method: HTTPMethod
    let headers: [String: String]?
    
    // Mock configuration
    var shouldSucceed: Bool = true
    var mockDelay: TimeInterval = 0.1
    var mockError: NetworkError = .serverError("Mock error")
    
    init(baseURL: String = "https://mock.api.com/", 
         endpoint: String = "", 
         method: HTTPMethod = .GET, 
         headers: [String: String]? = nil) {
        self.baseURL = baseURL
        self.endpoint = endpoint
        self.method = method
        self.headers = headers
    }
    
    var fullURL: String {
        return baseURL + endpoint
    }
    
    // Mock factory methods for different scenarios
    static func mockSuccess() -> MockAPIRouter {
        let router = MockAPIRouter()
        router.shouldSucceed = true
        router.mockDelay = 0.1
        return router
    }
    
    static func mockFailure(error: NetworkError = .serverError("Mock failure")) -> MockAPIRouter {
        let router = MockAPIRouter()
        router.shouldSucceed = false
        router.mockError = error
        router.mockDelay = 0.1
        return router
    }
    
    static func mockSlowResponse(delay: TimeInterval = 2.0) -> MockAPIRouter {
        let router = MockAPIRouter()
        router.shouldSucceed = true
        router.mockDelay = delay
        return router
    }
    
    static func mockNetworkTimeout() -> MockAPIRouter {
        let router = MockAPIRouter()
        router.shouldSucceed = false
        router.mockError = .serverError("Request timed out")
        router.mockDelay = 5.0
        return router
    }
}

// MARK: - Mock APIRouter Tests
class MockAPIRouterTests: XCTestCase {
    
    func testMockAPIRouterSuccess() {
        let router = MockAPIRouter.mockSuccess()
        
        XCTAssertTrue(router.shouldSucceed)
        XCTAssertEqual(router.mockDelay, 0.1)
        XCTAssertEqual(router.baseURL, "https://mock.api.com/")
        XCTAssertEqual(router.endpoint, "")
        XCTAssertEqual(router.method, .GET)
        XCTAssertNil(router.headers)
        XCTAssertEqual(router.fullURL, "https://mock.api.com/")
    }
    
    func testMockAPIRouterFailure() {
        let customError = NetworkError.serverError("Custom mock error")
        let router = MockAPIRouter.mockFailure(error: customError)
        
        XCTAssertFalse(router.shouldSucceed)
        XCTAssertEqual(router.mockError.localizedDescription, customError.localizedDescription)
        XCTAssertEqual(router.mockDelay, 0.1)
    }
    
    func testMockAPIRouterSlowResponse() {
        let router = MockAPIRouter.mockSlowResponse(delay: 3.0)
        
        XCTAssertTrue(router.shouldSucceed)
        XCTAssertEqual(router.mockDelay, 3.0)
    }
    
    func testMockAPIRouterNetworkTimeout() {
        let router = MockAPIRouter.mockNetworkTimeout()
        
        XCTAssertFalse(router.shouldSucceed)
        XCTAssertNotNil(router.mockError.localizedDescription)
        XCTAssertEqual(router.mockDelay, 5.0)
    }
    
    func testMockAPIRouterCustomConfiguration() {
        let headers = ["Authorization": "Bearer token", "Content-Type": "application/json"]
        let router = MockAPIRouter(
            baseURL: "https://custom.api.com/",
            endpoint: "api/v2/test",
            method: .POST,
            headers: headers
        )
        
        XCTAssertEqual(router.baseURL, "https://custom.api.com/")
        XCTAssertEqual(router.endpoint, "api/v2/test")
        XCTAssertEqual(router.method, .POST)
        XCTAssertEqual(router.headers, headers)
        XCTAssertEqual(router.fullURL, "https://custom.api.com/api/v2/test")
    }
    
    func testMockAPIRouterProtocolCompliance() {
        let router = MockAPIRouter.mockSuccess()
        
        // Test protocol compliance
        XCTAssertFalse(router.baseURL.isEmpty)
        XCTAssertNotNil(router.endpoint)
        XCTAssertNotNil(router.method)
    }
}

// MARK: - Mock Network Manager Tests
class MockNetworkManagerTests: XCTestCase {
    private var cancellables = Set<AnyCancellable>()
    
    override func tearDown() {
        cancellables.removeAll()
        super.tearDown()
    }
    
    func testMockNetworkManagerSuccess() {
        let manager = MockNetworkManagerWithRouter.mockSuccess()
        let expectation = XCTestExpectation(description: "Network success")
        
        manager.fetch(from: "https://test.api.com/")
            .sink(
                receiveCompletion: { completion in
                    if case .finished = completion {
                        expectation.fulfill()
                    }
                },
                receiveValue: { (_: PortfolioResponse) in }
            )
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 1.0)
        
        XCTAssertTrue(manager.fetchCalled)
        XCTAssertEqual(manager.lastEndpoint, "https://test.api.com/")
        XCTAssertEqual(manager.lastTimeout, 30.0)
    }
    
    func testMockNetworkManagerFailure() {
        let customError = NetworkError.serverError("Custom network error")
        let manager = MockNetworkManagerWithRouter.mockFailure(error: customError)
        let expectation = XCTestExpectation(description: "Network failure")
        
        manager.fetch(from: "https://test.api.com/")
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        XCTAssertEqual(error.localizedDescription, customError.localizedDescription)
                        expectation.fulfill()
                    }
                },
                receiveValue: { (_: PortfolioResponse) in }
            )
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 1.0)
        
        XCTAssertTrue(manager.fetchCalled)
    }
    
    func testMockNetworkManagerSlowResponse() {
        let manager = MockNetworkManagerWithRouter.mockSlowResponse(delay: 0.5)
        let expectation = XCTestExpectation(description: "Slow network response")
        let startTime = Date()
        
        manager.fetch(from: "https://test.api.com/")
            .sink(
                receiveCompletion: { completion in
                    if case .finished = completion {
                        let elapsedTime = Date().timeIntervalSince(startTime)
                        XCTAssertGreaterThanOrEqual(elapsedTime, 0.5)
                        expectation.fulfill()
                    }
                },
                receiveValue: { (_: PortfolioResponse) in }
            )
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 2.0)
    }
    
    func testMockNetworkManagerTimeout() {
        let manager = MockNetworkManagerWithRouter.mockNetworkTimeout()
        let expectation = XCTestExpectation(description: "Network timeout")
        
        manager.fetch(from: "https://test.api.com/")
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        XCTAssertNotNil(error.localizedDescription)
                        expectation.fulfill()
                    }
                },
                receiveValue: { (_: PortfolioResponse) in }
            )
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 10.0)
        
        // Verify the manager was configured correctly
        XCTAssertNotNil(manager.mockError.localizedDescription)
        XCTAssertEqual(manager.mockDelay, 5.0)
    }
    
    func testMockNetworkManagerWithCustomTimeout() {
        let manager = MockNetworkManagerWithRouter.mockSuccess()
        let expectation = XCTestExpectation(description: "Custom timeout")
        
        manager.fetch(from: "https://test.api.com/", timeout: 15.0)
            .sink(
                receiveCompletion: { completion in
                    if case .finished = completion {
                        expectation.fulfill()
                    }
                },
                receiveValue: { (_: PortfolioResponse) in }
            )
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 1.0)
        
        XCTAssertEqual(manager.lastTimeout, 15.0)
    }
}

// MARK: - Mock Network Manager with APIRouter Support
class MockNetworkManagerWithRouter: NetworkProtocol {
    var mockResult: Result<PortfolioResponse, NetworkError>?
    var fetchCalled = false
    var lastEndpoint: String?
    var lastTimeout: TimeInterval?
    
    // Mock configuration
    var shouldUseRouter: Bool = true
    var mockDelay: TimeInterval = 0.1
    var mockError: NetworkError = .serverError("Mock error")
    
    func fetch<T: Decodable>(from endpoint: String) -> AnyPublisher<T, NetworkError> {
        return fetch(from: endpoint, timeout: 30.0)
    }
    
    func fetch<T: Decodable>(from endpoint: String, timeout: TimeInterval) -> AnyPublisher<T, NetworkError> {
        fetchCalled = true
        lastEndpoint = endpoint
        lastTimeout = timeout
        
        // Simulate network delay
        return Future<T, NetworkError> { promise in
            DispatchQueue.global().asyncAfter(deadline: .now() + self.mockDelay) {
                if let mockResult = self.mockResult {
                    switch mockResult {
                    case .success(let portfolioResponse):
                        if let typedResponse = portfolioResponse as? T {
                            promise(.success(typedResponse))
                        } else {
                            promise(.failure(.decodingError))
                        }
                    case .failure(let error):
                        promise(.failure(error))
                    }
                } else {
                    // Use default mock behavior
                    promise(.failure(self.mockError))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    // Mock factory methods
    static func mockSuccess() -> MockNetworkManagerWithRouter {
        let manager = MockNetworkManagerWithRouter()
        manager.mockResult = .success(PortfolioResponse(data: PortfolioData(userHolding: [])))
        manager.mockDelay = 0.1
        return manager
    }
    
    static func mockFailure(error: NetworkError = .serverError("Mock failure")) -> MockNetworkManagerWithRouter {
        let manager = MockNetworkManagerWithRouter()
        manager.mockResult = .failure(error)
        manager.mockDelay = 0.1
        return manager
    }
    
    static func mockSlowResponse(delay: TimeInterval = 2.0) -> MockNetworkManagerWithRouter {
        let manager = MockNetworkManagerWithRouter()
        manager.mockResult = .success(PortfolioResponse(data: PortfolioData(userHolding: [])))
        manager.mockDelay = delay
        return manager
    }
    
    static func mockNetworkTimeout() -> MockNetworkManagerWithRouter {
        let manager = MockNetworkManagerWithRouter()
        manager.mockResult = .failure(.serverError("Request timed out"))
        manager.mockDelay = 5.0
        return manager
    }
} 

// MARK: - PortfolioViewModelProtocol Tests
class PortfolioViewModelProtocolTests: XCTestCase {
    
    var mockRepository: MockPortfolioRepository!
    var viewModel: PortfolioViewModel!
    private var cancellables = Set<AnyCancellable>()
    
    override func setUp() {
        super.setUp()
        mockRepository = MockPortfolioRepository()
        viewModel = PortfolioViewModel(repository: mockRepository)
    }
    
    override func tearDown() {
        cancellables.removeAll()
        viewModel = nil
        mockRepository = nil
        super.tearDown()
    }
    
    // MARK: - Protocol Property Tests
    
    func testPortfolioViewModelProtocolProperties() {
        
        // Test all required protocol properties
        let protocolViewModel = viewModel as PortfolioViewModelProtocol
        
        // Initial state
        XCTAssertEqual(protocolViewModel.holdings.count, 0)
        XCTAssertNil(protocolViewModel.portfolio)
        XCTAssertFalse(protocolViewModel.isLoading)
        XCTAssertNil(protocolViewModel.errorMessage)
    }
    
    func testPortfolioViewModelProtocolHoldingsProperty() {
        let mockHoldings = [
            Holding(symbol: "AAPL", quantity: 10, ltp: 150.0, avgPrice: 140.0, close: 148.0),
            Holding(symbol: "GOOGL", quantity: 5, ltp: 2800.0, avgPrice: 2750.0, close: 2790.0)
        ]
        let mockPortfolio = Portfolio(holdings: mockHoldings)
        
        mockRepository.mockResult = .success(mockPortfolio)
        
        let expectation = XCTestExpectation(description: "Holdings updated")
        viewModel.portfolioPublisher
            .sink { _ in
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.fetchPortfolio()
        wait(for: [expectation], timeout: 1.0)
        
        // Test holdings property through protocol
        let protocolViewModel = viewModel as PortfolioViewModelProtocol
        XCTAssertEqual(protocolViewModel.holdings.count, 2)
        XCTAssertEqual(protocolViewModel.holdings[0].symbol, "AAPL")
        XCTAssertEqual(protocolViewModel.holdings[1].symbol, "GOOGL")
    }
    
    func testPortfolioViewModelProtocolPortfolioProperty() {
        let mockHoldings = [
            Holding(symbol: "TEST", quantity: 100, ltp: 110.0, avgPrice: 100.0, close: 105.0)
        ]
        let mockPortfolio = Portfolio(holdings: mockHoldings)
        
        mockRepository.mockResult = .success(mockPortfolio)
        
        let expectation = XCTestExpectation(description: "Portfolio updated")
        viewModel.portfolioPublisher
            .sink { _ in
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.fetchPortfolio()
        wait(for: [expectation], timeout: 1.0)
        
        // Test portfolio property through protocol
        let protocolViewModel = viewModel as PortfolioViewModelProtocol
        XCTAssertNotNil(protocolViewModel.portfolio)
        XCTAssertEqual(protocolViewModel.portfolio?.holdings.count, 1)
        XCTAssertEqual(protocolViewModel.portfolio?.holdings[0].symbol, "TEST")
    }
    
    func testPortfolioViewModelProtocolLoadingProperty() {
        let expectation = XCTestExpectation(description: "Loading state changed")
        var loadingStates: [Bool] = []
        
        viewModel.loadingPublisher
            .sink { isLoading in
                loadingStates.append(isLoading)
                if loadingStates.count >= 2 {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)
        
        viewModel.fetchPortfolio()
        wait(for: [expectation], timeout: 1.0)
        
        // Test loading property through protocol
        let protocolViewModel = viewModel as PortfolioViewModelProtocol
        XCTAssertTrue(loadingStates.contains(true)) // Should have been true during fetch
        XCTAssertTrue(loadingStates.contains(false)) // Should have been false after completion
    }
    
    func testPortfolioViewModelProtocolErrorMessageProperty() {
        let mockError = NetworkError.serverError("Test error message")
        mockRepository.mockResult = .failure(mockError)
        
        let expectation = XCTestExpectation(description: "Error message updated")
        viewModel.errorPublisher
            .compactMap { $0 }
            .sink { _ in
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.fetchPortfolio()
        wait(for: [expectation], timeout: 1.0)
        
        // Test errorMessage property through protocol
        let protocolViewModel = viewModel as PortfolioViewModelProtocol
        XCTAssertNotNil(protocolViewModel.errorMessage)

    }
    
    // MARK: - Protocol Method Tests
    
    func testPortfolioViewModelProtocolFetchPortfolioMethod() {
        let mockHoldings = [
            Holding(symbol: "TEST", quantity: 50, ltp: 120.0, avgPrice: 100.0, close: 125.0)
        ]
        let mockPortfolio = Portfolio(holdings: mockHoldings)
        
        mockRepository.mockResult = .success(mockPortfolio)
        
        let expectation = XCTestExpectation(description: "Portfolio fetched via protocol")
        let protocolViewModel = viewModel as PortfolioViewModelProtocol
        
        // Test fetchPortfolio method through protocol
        protocolViewModel.fetchPortfolio()
        
        viewModel.portfolioPublisher
            .sink { _ in
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        wait(for: [expectation], timeout: 1.0)
        
        // Verify the method worked through protocol
        XCTAssertEqual(protocolViewModel.holdings.count, 1)
        XCTAssertNotNil(protocolViewModel.portfolio)
    }
    
    func testPortfolioViewModelProtocolGetHoldingMethod() {
        let mockHoldings = [
            Holding(symbol: "FIRST", quantity: 100, ltp: 110.0, avgPrice: 100.0, close: 105.0),
            Holding(symbol: "SECOND", quantity: 200, ltp: 220.0, avgPrice: 200.0, close: 210.0)
        ]
        let mockPortfolio = Portfolio(holdings: mockHoldings)
        
        mockRepository.mockResult = .success(mockPortfolio)
        
        let expectation = XCTestExpectation(description: "Portfolio fetched for getHolding test")
        viewModel.portfolioPublisher
            .sink { _ in
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.fetchPortfolio()
        wait(for: [expectation], timeout: 1.0)
        
        // Test getHolding method through protocol
        let protocolViewModel = viewModel as PortfolioViewModelProtocol
        
        let firstHolding = protocolViewModel.getHolding(at: 0)
        let secondHolding = protocolViewModel.getHolding(at: 1)
        let invalidHolding = protocolViewModel.getHolding(at: 2)
        let negativeHolding = protocolViewModel.getHolding(at: -1)
        
        XCTAssertNotNil(firstHolding)
        XCTAssertEqual(firstHolding?.symbol, "FIRST")
        XCTAssertNotNil(secondHolding)
        XCTAssertEqual(secondHolding?.symbol, "SECOND")
        XCTAssertNil(invalidHolding)
        XCTAssertNil(negativeHolding)
    }
    
    func testPortfolioViewModelProtocolGetHoldingCountMethod() {
        let mockHoldings = [
            Holding(symbol: "ONE", quantity: 100, ltp: 110.0, avgPrice: 100.0, close: 105.0),
            Holding(symbol: "TWO", quantity: 200, ltp: 220.0, avgPrice: 200.0, close: 210.0),
            Holding(symbol: "THREE", quantity: 300, ltp: 330.0, avgPrice: 300.0, close: 315.0)
        ]
        let mockPortfolio = Portfolio(holdings: mockHoldings)
        
        mockRepository.mockResult = .success(mockPortfolio)
        
        let expectation = XCTestExpectation(description: "Portfolio fetched for getHoldingCount test")
        viewModel.portfolioPublisher
            .sink { _ in
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.fetchPortfolio()
        wait(for: [expectation], timeout: 1.0)
        
        // Test getHoldingCount method through protocol
        let protocolViewModel = viewModel as PortfolioViewModelProtocol
        XCTAssertEqual(protocolViewModel.getHoldingCount(), 3)
    }
    
    func testPortfolioViewModelProtocolUpdateSelectedSegmentMethod() {
        let mockHoldings = [
            Holding(symbol: "GAINER", quantity: 100, ltp: 120.0, avgPrice: 100.0, close: 125.0),
            Holding(symbol: "LOSER", quantity: 200, ltp: 80.0, avgPrice: 100.0, close: 75.0)
        ]
        let mockPortfolio = Portfolio(holdings: mockHoldings)
        
        mockRepository.mockResult = .success(mockPortfolio)
        
        let expectation = XCTestExpectation(description: "Portfolio fetched for segment test")
        viewModel.portfolioPublisher
            .sink { _ in
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.fetchPortfolio()
        wait(for: [expectation], timeout: 1.0)
        
        // Test updateSelectedSegment method through protocol
        let protocolViewModel = viewModel as PortfolioViewModelProtocol
        
        // Test gainers segment
        protocolViewModel.updateSelectedSegment(1)
        XCTAssertEqual(viewModel.selectedSegment, 1)
        
        // Test losers segment
        protocolViewModel.updateSelectedSegment(2)
        XCTAssertEqual(viewModel.selectedSegment, 2)
        
        // Test all segment
        protocolViewModel.updateSelectedSegment(0)
        XCTAssertEqual(viewModel.selectedSegment, 0)
    }
    
    func testPortfolioViewModelProtocolUpdateSearchTextMethod() {
        let mockHoldings = [
            Holding(symbol: "APPLE", quantity: 100, ltp: 110.0, avgPrice: 100.0, close: 105.0),
            Holding(symbol: "GOOGLE", quantity: 200, ltp: 220.0, avgPrice: 200.0, close: 210.0)
        ]
        let mockPortfolio = Portfolio(holdings: mockHoldings)
        
        mockRepository.mockResult = .success(mockPortfolio)
        
        let expectation = XCTestExpectation(description: "Portfolio fetched for search test")
        viewModel.portfolioPublisher
            .sink { _ in
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.fetchPortfolio()
        wait(for: [expectation], timeout: 1.0)
        
        // Test updateSearchText method through protocol
        let protocolViewModel = viewModel as PortfolioViewModelProtocol
        
        // Test search functionality
        protocolViewModel.updateSearchText("APPLE")
        XCTAssertEqual(viewModel.searchText, "APPLE")
        
        protocolViewModel.updateSearchText("GOOGLE")
        XCTAssertEqual(viewModel.searchText, "GOOGLE")
        
        protocolViewModel.updateSearchText("")
        XCTAssertEqual(viewModel.searchText, "")
    }
    
    // MARK: - Protocol Publisher Tests
    
    func testPortfolioViewModelProtocolPortfolioPublisher() {
        let mockHoldings = [
            Holding(symbol: "TEST", quantity: 100, ltp: 110.0, avgPrice: 100.0, close: 105.0)
        ]
        let mockPortfolio = Portfolio(holdings: mockHoldings)
        
        mockRepository.mockResult = .success(mockPortfolio)
        
        let expectation = XCTestExpectation(description: "Portfolio publisher via protocol")
        let protocolViewModel = viewModel as PortfolioViewModelProtocol
        
        protocolViewModel.portfolioPublisher
            .sink { portfolio in
                XCTAssertEqual(portfolio.holdings.count, 1)
                XCTAssertEqual(portfolio.holdings[0].symbol, "TEST")
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        protocolViewModel.fetchPortfolio()
        wait(for: [expectation], timeout: 1.0)
    }
    
    func testPortfolioViewModelProtocolLoadingPublisher() {
        let expectation = XCTestExpectation(description: "Loading publisher via protocol")
        let protocolViewModel = viewModel as PortfolioViewModelProtocol
        
        protocolViewModel.loadingPublisher
            .sink { isLoading in
                if !isLoading {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)
        
        protocolViewModel.fetchPortfolio()
        wait(for: [expectation], timeout: 1.0)
    }
    
    func testPortfolioViewModelProtocolErrorPublisher() {
        let mockError = NetworkError.serverError("Protocol test error")
        mockRepository.mockResult = .failure(mockError)
        
        let expectation = XCTestExpectation(description: "Error publisher via protocol")
        let protocolViewModel = viewModel as PortfolioViewModelProtocol
        
        protocolViewModel.errorPublisher
            .compactMap { $0 }
            .sink { errorMessage in
                XCTAssertNotNil(errorMessage)
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        protocolViewModel.fetchPortfolio()
        wait(for: [expectation], timeout: 1.0)
    }
    
    func testPortfolioViewModelProtocolFilteredHoldingsPublisher() {
        let mockHoldings = [
            Holding(symbol: "PROFIT", quantity: 100, ltp: 120.0, avgPrice: 100.0, close: 125.0),
            Holding(symbol: "LOSS", quantity: 200, ltp: 80.0, avgPrice: 100.0, close: 75.0)
        ]
        let mockPortfolio = Portfolio(holdings: mockHoldings)
        
        mockRepository.mockResult = .success(mockPortfolio)
        
        let expectation = XCTestExpectation(description: "Filtered holdings publisher via protocol")
        let protocolViewModel = viewModel as PortfolioViewModelProtocol
        
        protocolViewModel.filteredHoldingsPublisher
            .sink { holdings in
                if holdings.count == 2 {
                    expectation.fulfill()
                }
            }
            .store(in: &cancellables)
        
        protocolViewModel.fetchPortfolio()
        wait(for: [expectation], timeout: 1.0)
    }
    
    func testPortfolioViewModelProtocolTotalValuePublisher() {
        let mockHoldings = [
            Holding(symbol: "VALUE", quantity: 100, ltp: 110.0, avgPrice: 100.0, close: 105.0)
        ]
        let mockPortfolio = Portfolio(holdings: mockHoldings)
        
        mockRepository.mockResult = .success(mockPortfolio)
        
        let expectation = XCTestExpectation(description: "Total value publisher via protocol")
        let protocolViewModel = viewModel as PortfolioViewModelProtocol
        
        protocolViewModel.totalValuePublisher
            .sink { totalValue in
                XCTAssertEqual(totalValue, 11000.0) // 100 * 110.0
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        protocolViewModel.fetchPortfolio()
        wait(for: [expectation], timeout: 1.0)
    }
    
    func testPortfolioViewModelProtocolTotalPnlPublisher() {
        let mockHoldings = [
            Holding(symbol: "PNL", quantity: 100, ltp: 110.0, avgPrice: 100.0, close: 105.0)
        ]
        let mockPortfolio = Portfolio(holdings: mockHoldings)
        
        mockRepository.mockResult = .success(mockPortfolio)
        
        let expectation = XCTestExpectation(description: "Total PnL publisher via protocol")
        let protocolViewModel = viewModel as PortfolioViewModelProtocol
        
        protocolViewModel.totalPnlPublisher
            .sink { totalPnl in
                XCTAssertEqual(totalPnl, 1000.0) // (110.0 - 100.0) * 100
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        protocolViewModel.fetchPortfolio()
        wait(for: [expectation], timeout: 1.0)
    }
} 
