//
//  PortfolioViewController.swift
//  Sushant_Demo
//
//  Created by Sushant Alone on 17/08/25.
//

import UIKit
import Combine

class PortfolioViewController: UIViewController {
    private let viewModel: PortfolioViewModelProtocol
    private let coordinator: Coordinator
    private var cancellables = Set<AnyCancellable>()
    
    private let headerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.systemBlue
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let portfolioTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Portfolio"
        label.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        label.textColor = .white
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let segmentedControl: UISegmentedControl = {
        let segmentedControl = UISegmentedControl(items: ["All", "Gainers", "Losers"])
        segmentedControl.selectedSegmentIndex = 0
        segmentedControl.translatesAutoresizingMaskIntoConstraints = false
        return segmentedControl
    }()
    
    private let tableView: UITableView = {
        let tableView = UITableView()
        tableView.backgroundColor = .systemBackground
        tableView.translatesAutoresizingMaskIntoConstraints = false
        return tableView
    }()
    
    private let portfolioSummaryView = PortfolioSummaryView()
    
    private let refreshControl: UIRefreshControl = {
        let refreshControl = UIRefreshControl()
        refreshControl.attributedTitle = NSAttributedString(string: "Pull to refresh")
        return refreshControl
    }()
    
    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()
    
    private var isPortfolioSummaryExpanded = false
    private var portfolioSummaryHeightConstraint: NSLayoutConstraint!
    
    init(viewModel: PortfolioViewModelProtocol, coordinator: Coordinator) {
        self.viewModel = viewModel
        self.coordinator = coordinator
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTableView()
        setupBindings()
        viewModel.fetchPortfolio()

        navigationController?.setNavigationBarHidden(true, animated: false)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        view.addSubview(headerView)
        headerView.addSubview(portfolioTitleLabel)
        view.addSubview(segmentedControl)
        view.addSubview(tableView)
        view.addSubview(portfolioSummaryView)
        view.addSubview(loadingIndicator)
        
        portfolioSummaryHeightConstraint = portfolioSummaryView.heightAnchor.constraint(equalToConstant: 60)
        
        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: 120),
            
            portfolioTitleLabel.centerXAnchor.constraint(equalTo: headerView.centerXAnchor),
            portfolioTitleLabel.centerYAnchor.constraint(equalTo: headerView.centerYAnchor, constant: 20),
            
            segmentedControl.topAnchor.constraint(equalTo: headerView.bottomAnchor, constant: 16),
            segmentedControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            segmentedControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            tableView.topAnchor.constraint(equalTo: segmentedControl.bottomAnchor, constant: 16),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: portfolioSummaryView.topAnchor, constant: -16),
            
            portfolioSummaryView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            portfolioSummaryView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            portfolioSummaryView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            portfolioSummaryHeightConstraint,
            
            loadingIndicator.centerXAnchor.constraint(equalTo: tableView.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: tableView.centerYAnchor)
        ])
        
        segmentedControl.addTarget(self, action: #selector(segmentedControlChanged), for: .valueChanged)
        
        portfolioSummaryView.expandPublisher
            .sink { [weak self] in
                self?.handlePortfolioSummaryExpand()
            }
            .store(in: &cancellables)
    }
    
    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(HoldingCell.self, forCellReuseIdentifier: HoldingCell.identifier)
        tableView.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        tableView.refreshControl = refreshControl
    }
    
    private func setupBindings() {
        // Combine-based bindings
        viewModel.portfolioPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] portfolio in
                self?.portfolioSummaryView.configure(with: portfolio)
            }
            .store(in: &cancellables)
        
        viewModel.filteredHoldingsPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.tableView.reloadData()
            }
            .store(in: &cancellables)
        
        viewModel.loadingPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isLoading in
                if isLoading {
                    self?.loadingIndicator.startAnimating()
                } else {
                    self?.loadingIndicator.stopAnimating()
                }
            }
            .store(in: &cancellables)
        
        viewModel.errorPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] errorMessage in
                guard let errorMessage = errorMessage else { return }
                let alert = UIAlertController(title: "Error", message: errorMessage, preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: "OK", style: .default))
                self?.present(alert, animated: true)
            }
            .store(in: &cancellables)
        
        // Refresh control with Combine
        refreshControl.publisher(for: .valueChanged)
            .sink { [weak self] _ in
                self?.viewModel.refreshPortfolio()
            }
            .store(in: &cancellables)
        
        // Stop refresh control when loading completes
        viewModel.loadingPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isLoading in
                if !isLoading {
                    self?.refreshControl.endRefreshing()
                }
            }
            .store(in: &cancellables)
    }
    
    @objc private func segmentedControlChanged() {
        viewModel.updateSelectedSegment(segmentedControl.selectedSegmentIndex)
    }
    
    private func handlePortfolioSummaryExpand() {
        isPortfolioSummaryExpanded.toggle()
        
        portfolioSummaryView.setExpanded(isPortfolioSummaryExpanded)
        
        let newHeight: CGFloat = isPortfolioSummaryExpanded ? 200 : 60
        
        UIView.animate(withDuration: 0.3) {
            self.portfolioSummaryHeightConstraint.constant = newHeight
            self.view.layoutIfNeeded()
        }
    }
}

extension PortfolioViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.getHoldingCount()
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: HoldingCell.identifier, for: indexPath) as? HoldingCell else {
            return UITableViewCell()
        }
        
        if let holding = viewModel.getHolding(at: indexPath.row) {
            cell.configure(with: holding)
        }
        
        return cell
    }
}

extension PortfolioViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 80
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }
}

// MARK: - Combine Extensions
extension UISearchTextField {
    var textPublisher: AnyPublisher<String, Never> {
        NotificationCenter.default
            .publisher(for: UISearchTextField.textDidChangeNotification, object: self)
            .compactMap { notification in
                (notification.object as? UISearchTextField)?.text ?? ""
            }
            .eraseToAnyPublisher()
    }
}

extension UIControl {
    func publisher(for events: UIControl.Event) -> AnyPublisher<Void, Never> {
        let subject = PassthroughSubject<Void, Never>()
        
        let action = UIAction { _ in
            subject.send(())
        }
        
        addAction(action, for: events)
        
        return subject.eraseToAnyPublisher()
    }
} 
