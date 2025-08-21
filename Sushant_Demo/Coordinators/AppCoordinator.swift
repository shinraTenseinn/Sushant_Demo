import UIKit

class AppCoordinator: Coordinator {
    var childCoordinators: [Coordinator] = []
    var navigationController: UINavigationController
    
    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
    }
    
    func start() {
        let portfolioCoordinator = PortfolioCoordinator(navigationController: navigationController)
        addChildCoordinator(portfolioCoordinator)
        portfolioCoordinator.start()
    }
} 