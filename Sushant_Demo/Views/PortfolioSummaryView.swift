//
//  PortfolioSummaryView.swift
//  Sushant_Demo
//
//  Created by Sushant Alone on 17/08/25.
//

import UIKit
import Combine

class PortfolioSummaryView: UIView {
    
    private(set) var isExpanded = false
    private let expandSubject = PassthroughSubject<Void, Never>()
    var expandPublisher: AnyPublisher<Void, Never> {
        expandSubject.eraseToAnyPublisher()
    }
    
    // Add publisher for expanded state
    private let expandedStateSubject = CurrentValueSubject<Bool, Never>(false)
    var expandedStatePublisher: AnyPublisher<Bool, Never> {
        expandedStateSubject.eraseToAnyPublisher()
    }
    
    private var cancellables = Set<AnyCancellable>()
    
    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.lightGray.withAlphaComponent(0.3)
        view.layer.cornerRadius = 12
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Profit & Loss*"
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textColor = UIColor.darkGray
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    let expandButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("^", for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .bold)
        button.setTitleColor(UIColor.darkGray, for: .normal)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let valueLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        label.textAlignment = .right
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let blueUnderline: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.systemBlue
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let summaryStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 12
        stackView.distribution = .fillEqually
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.isHidden = true
        return stackView
    }()
    
    private let currentValueRow = PortfolioSummaryRow(title: "Current value*")
    private let totalInvestmentRow = PortfolioSummaryRow(title: "Total investment*")
    private let todayPnlRow = PortfolioSummaryRow(title: "Today's Profit & Loss*")
    
    override init(frame: CGRect) {
        super.init(frame: CGRect.zero)
        setupUI()
        setupActions()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = .clear
        translatesAutoresizingMaskIntoConstraints = false
        
        addSubview(containerView)
        containerView.addSubview(titleLabel)
        containerView.addSubview(expandButton)
        containerView.addSubview(valueLabel)
        containerView.addSubview(blueUnderline)
        containerView.addSubview(summaryStackView)
        
        summaryStackView.addArrangedSubview(currentValueRow)
        summaryStackView.addArrangedSubview(totalInvestmentRow)
        summaryStackView.addArrangedSubview(todayPnlRow)
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: topAnchor),
            containerView.leadingAnchor.constraint(equalTo: leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: bottomAnchor),
            
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            titleLabel.heightAnchor.constraint(equalToConstant: 30),
            
            expandButton.leadingAnchor.constraint(equalTo: titleLabel.trailingAnchor, constant: 8),
            expandButton.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor),
            expandButton.widthAnchor.constraint(equalToConstant: 20),
            expandButton.heightAnchor.constraint(equalToConstant: 20),
            
            valueLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            valueLabel.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor),
            valueLabel.leadingAnchor.constraint(greaterThanOrEqualTo: expandButton.trailingAnchor, constant: 16),
            
            blueUnderline.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            blueUnderline.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            blueUnderline.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
            blueUnderline.heightAnchor.constraint(equalToConstant: 3),
            
            summaryStackView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            summaryStackView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            summaryStackView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 16),
            summaryStackView.bottomAnchor.constraint(equalTo: blueUnderline.topAnchor, constant: -16)
        ])
    }
    
    private func setupActions() {
        expandButton.addTarget(self, action: #selector(expandButtonTapped), for: .touchUpInside)
    }
    
    @objc private func expandButtonTapped() {
        isExpanded.toggle()
        updateExpandButton()
        expandSubject.send()
    }
    
    private func updateExpandButton() {
        let rotation = isExpanded ? CGAffineTransform(rotationAngle: .pi) : .identity
        UIView.animate(withDuration: 0.3) {
            self.expandButton.transform = rotation
        }
    }
    
    func configure(with portfolio: Portfolio) {
        let totalPnl = portfolio.totalPnl
        let percentage = portfolio.totalPnlPercentage
        
        let valueText = "₹\(String(format: "%.2f", totalPnl)) (\(String(format: "%.2f", percentage))%)"
        valueLabel.text = valueText
        
        if totalPnl >= 0 {
            valueLabel.textColor = UIColor.systemGreen
        } else {
            valueLabel.textColor = UIColor.systemRed
        }
        
        currentValueRow.configure(value: portfolio.currentValue, isCurrency: true)
        totalInvestmentRow.configure(value: portfolio.totalInvestment, isCurrency: true)
        todayPnlRow.configure(value: portfolio.todayPnl, isCurrency: true)
    }
    
    func setExpanded(_ expanded: Bool) {
        isExpanded = expanded
        expandedStateSubject.send(expanded)
        updateExpandButton()
        
        setNeedsLayout()
        UIView.animate(withDuration: 0.3) {
            self.summaryStackView.isHidden = !expanded
            self.layoutIfNeeded()
        }
    }
}

private class PortfolioSummaryRow: UIView {
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        label.textColor = .darkGray
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let valueLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        label.textColor = .black
        label.textAlignment = .right
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    init(title: String) {
        super.init(frame: .zero)
        titleLabel.text = title
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        addSubview(titleLabel)
        addSubview(valueLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
            
            valueLabel.trailingAnchor.constraint(equalTo: trailingAnchor),
            valueLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
            valueLabel.leadingAnchor.constraint(greaterThanOrEqualTo: titleLabel.trailingAnchor, constant: 16)
        ])
    }
    
    func configure(value: Double, isCurrency: Bool) {
        let formatter = NumberFormatter()
        formatter.numberStyle = isCurrency ? .currency : .decimal
        formatter.currencySymbol = "₹ "
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        
        let formattedValue = formatter.string(from: NSNumber(value: value)) ?? "₹ 0.00"
        valueLabel.text = formattedValue
        
        if value >= 0 {
            valueLabel.textColor = UIColor.systemGreen
        } else {
            valueLabel.textColor = UIColor.systemRed
        }
    }
} 
