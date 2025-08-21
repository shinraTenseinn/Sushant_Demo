# Portfolio iOS App

A modern iOS portfolio application built with Swift, following Clean Architecture and MVVM design patterns, enhanced with Combine framework for reactive programming.

## Features

- **Portfolio Holdings Display**: Shows a list of stock holdings with LTP, quantity, and P&L
- **Collapsible Portfolio Summary**: Expandable view showing current value, total investment, and P&L
- **Real-time Data**: Fetches portfolio data from API endpoint with comprehensive mocking
- **Modern UI**: Clean, responsive interface following Apple's Human Interface Guidelines
- **Automatic Calculations**: Computes P&L, current value, and investment amounts
- **Pull-to-Refresh**: Swipe down to refresh portfolio data
- **Reactive Architecture**: Combine-based data flow and UI updates

## Architecture

### Clean Architecture + MVVM + Combine
- **Models**: Data structures for holdings and portfolio with Codable support
- **ViewModels**: Business logic and reactive data binding using Combine
- **Views**: UI components and custom views with reactive updates
- **Repository**: Data access layer with protocol-based design
- **Network**: API communication layer with comprehensive mocking
- **Protocols**: Extensive use of protocols for testability and dependency injection

### Coordinator Pattern
- **AppCoordinator**: Main application flow coordinator
- **PortfolioCoordinator**: Portfolio screen coordinator
- **Parent-Child Coordinator**: Hierarchical navigation management

### Protocol-Oriented Programming
- All major components implement protocols for testability
- Dependency injection through protocol conformance
- Easy mocking for unit tests and integration tests
- `PortfolioViewModelProtocol` for view model abstraction

### Combine Framework Integration
- **Reactive Data Flow**: Publishers and subscribers for data binding
- **UI Updates**: Automatic UI updates based on data changes
- **Error Handling**: Reactive error propagation and handling
- **Loading States**: Reactive loading state management

## Project Structure

```
Sushant_Demo/
├── Protocols/
│   ├── Coordinator.swift
│   ├── NetworkProtocol.swift
│   ├── PortfolioViewModelProtocol.swift
│   └── RepositoryProtocol.swift
├── Network/
│   ├── NetworkManager.swift
│   ├── PortfolioAPIRouter.swift
│   └── APIRouter.swift
├── Models/
│   ├── Holding.swift
│   ├── Portfolio.swift
│   ├── PortfolioResponse.swift
│   ├── PortfolioData.swift
│   └── PortfolioSummary.swift
├── Repository/
│   └── PortfolioRepository.swift
├── ViewModels/
│   └── PortfolioViewModel.swift
├── Views/
│   ├── HoldingCell.swift
│   └── PortfolioSummaryView.swift
├── ViewControllers/
│   └── PortfolioViewController.swift
├── Coordinators/
│   ├── AppCoordinator.swift
│   └── PortfolioCoordinator.swift
├── Extensions/
│   └── UIControl+Combine.swift
└── AppDelegate.swift & SceneDelegate.swift
```

## Key Components

### 1. Network Layer
- `NetworkManager`: Handles HTTP requests with Combine publishers, timeout handling, and retry logic
- `PortfolioAPIRouter`: Defines API endpoints and configurations conforming to `APIRouter` protocol
- `APIRouter`: Protocol defining network routing requirements
- Error handling with custom `NetworkError` enum and reactive error propagation
- Comprehensive mocking for testing without network calls

### 2. Data Models
- `Holding`: Individual stock holding with computed properties for P&L calculations
- `Portfolio`: Portfolio summary with calculated values and Codable support
- `PortfolioResponse`: API response wrapper for data parsing
- `PortfolioData`: Data container for API response structure
- `PortfolioSummary`: Aggregated portfolio data for reactive updates
- Automatic P&L calculations and formatting with reactive publishers

### 3. Custom Views
- `HoldingCell`: Custom table view cell for holdings with proper alignment and constraints
- `PortfolioSummaryView`: Expandable portfolio summary with smooth animations
- Programmatic UI with Auto Layout constraints and reactive state management
- Combine-based view state updates and user interactions

### 4. MVVM + Combine Implementation
- `PortfolioViewModel`: Business logic and reactive data binding using Combine publishers
- `PortfolioViewModelProtocol`: Protocol defining view model interface for testing
- Reactive updates through Combine publishers and subscribers
- Clear separation of concerns with protocol-based architecture
- Segment-based filtering (All, Gainers, Losers)

### 5. Extensions
- `UIControl+Combine`: Combine publishers for control events
- Reactive UI components for seamless Combine integration

## API Response Structure

The app expects the following JSON structure from the API:

```json
{
  "data": {
    "userHolding": [
      {
        "symbol": "MAHABANK",
        "quantity": 990,
        "ltp": 38.05,
        "avgPrice": 35,
        "close": 40
      }
    ]
  }
}
```

## Setup Instructions

### Prerequisites
- Xcode 12.0 or later
- iOS 12.0+ deployment target
- Swift 5.0
- Combine framework (iOS 13.0+ for full features)

### Installation
1. Clone the repository
2. Open `Sushant_Demo.xcodeproj` in Xcode
3. Select your target device or simulator
4. Build and run the project (⌘+R)

### API Configuration
The app uses the provided API endpoint with comprehensive mocking:
```
https://35dee773a9ec441e9f38d5fc249406ce.api.mockbin.io/
```

**Note**: All API calls are mocked for testing and development purposes.

## Unit Testing

The project includes comprehensive unit tests with extensive mocking:

### Test Coverage
- **`PortfolioViewModelTests`**: Main view model tests with Combine integration
- **`PortfolioViewModelProtocolTests`**: Protocol conformance and interface validation
- **`MockAPIRouterTests`**: Router behavior and configuration testing
- **`MockNetworkManagerTests`**: Network layer mocking and timeout handling
- **`RepositoryIntegrationTests`**: Repository and network integration testing
- **`APIRouterTests`**: Router protocol compliance and URL generation

### Mock Implementations
- **`MockPortfolioRepository`**: Repository mocking for isolated testing
- **`MockNetworkManager`**: Network layer mocking with configurable delays and errors
- **`MockAPIRouter`**: Router mocking for testing endpoint configurations
- **`MockNetworkManagerWithRouter`**: Enhanced network mocking with router support

### Testing Features
- **Protocol Testing**: Comprehensive testing of all protocol requirements
- **Combine Testing**: Publisher and subscriber testing with expectations
- **Mock Testing**: Isolated testing without external dependencies
- **Error Scenarios**: Network errors, timeouts, and edge case testing
- **Performance Testing**: Mock delays and timeout handling validation

To run tests:
1. Select the test target in Xcode
2. Press ⌘+U or go to Product → Test
3. Run specific test classes or individual test methods

## Design Decisions

### 1. No Storyboards
- All UI is created programmatically
- Better version control and team collaboration
- More control over view lifecycle and constraints

### 2. Coordinator Pattern
- Centralized navigation management
- Easy to add new screens and flows
- Testable navigation logic with protocol-based design

### 3. Protocol-Oriented Design
- Easy dependency injection through protocols
- Simple mocking for comprehensive testing
- Loose coupling between components
- `PortfolioViewModelProtocol` for view model abstraction

### 4. Combine Framework Integration
- Reactive programming paradigm for data flow
- Automatic UI updates based on data changes
- Reactive error handling and loading states

### 5. Comprehensive Mocking
- No actual network calls during testing
- Configurable mock responses and delays
- Isolated testing environment
- Fast and reliable test execution

### 6. Custom Portfolio Summary View
- No reliance on UITableView header/footer
- Smooth animations and transitions with Combine
- Reactive state management
- Customizable expansion behavior

## Color Scheme

- **Positive P&L**: System Green (#34C759)
- **Negative P&L**: System Red (#FF3B30)
- **Header Background**: Dark Blue (#1A3366)
- **Tab Bar**: Light Gray with transparency
- **Refresh Control**: System refresh control styling

## Performance Considerations

- Efficient table view cell reuse with proper constraints
- Minimal memory allocations through Combine publishers
- Background API calls with main thread UI updates
- Proper constraint management to avoid layout issues
- Reactive data flow reducing unnecessary UI updates

## Recent Improvements

### Combine Integration
- ✅ **Reactive Data Flow**: Publishers and subscribers throughout the app
- ✅ **Pull-to-Refresh**: Reactive refresh control integration
- ✅ **UI State Management**: Loading, error, and data states via Combine

### Enhanced Testing
- ✅ **Protocol Testing**: Comprehensive `PortfolioViewModelProtocol` validation
- ✅ **Mock Infrastructure**: Extensive mocking for network and repository layers
- ✅ **Combine Testing**: Publisher and subscriber testing with expectations
- ✅ **Integration Testing**: Repository and network layer integration tests

### Architecture Refinements
- ✅ **APIRouter Restoration**: Restored and enhanced router protocol system
- ✅ **Protocol Compliance**: Enhanced protocol conformance and validation
- ✅ **Error Handling**: Improved error propagation and user feedback
- ✅ **UI Improvements**: Fixed header positioning, label visibility, and cell alignment

## Future Enhancements

- Add sorting and filtering capabilities with reactive updates
- Add portfolio performance charts using Combine data streams
- Support for multiple portfolios with reactive switching
- Push notifications for price alerts with background processing
- Offline support with local data persistence
- Real-time price updates using WebSocket connections

## Requirements Compliance

✅ **Architecture**: Clean Architecture + MVVM + Combine  
✅ **Responsibility Segregation**: Clear module separation with protocols  
✅ **iOS Specific**: Clean UI, no constraint warnings, programmatic UI  
✅ **Protocol-Oriented**: All major components use protocols with comprehensive testing  
✅ **Unit Tests**: Extensive test coverage with mocking and protocol validation  
✅ **No Storyboards**: 100% programmatic UI with Auto Layout  
✅ **Coordinator Pattern**: Parent-child coordinator hierarchy  
✅ **Custom Portfolio Summary View**: No HeaderFooter usage with smooth animations  
✅ **Color Coding**: Proper P&L color implementation  
✅ **Combine Integration**: Reactive programming throughout the app  
✅ **Pull-to-Refresh**: Reactive refresh control integration  
✅ **Comprehensive Mocking**: No external dependencies in testing  

## Contact

For questions or support, please refer to the project documentation or contact the development team.

---

**Swift Version**: 5.0+  
**iOS Target**: 12.0+  
**Combine Support**: iOS 13.0+ (with fallbacks for iOS 12.0) 
