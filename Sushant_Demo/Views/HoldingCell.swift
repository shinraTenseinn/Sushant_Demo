//
//  HoldingCell.swift
//  Sushant_Demo
//
//  Created by Sushant Alone on 17/08/25.
//

import UIKit

class HoldingCell: UITableViewCell {
    static let identifier = "HoldingCell"
    
    private let symbolLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        label.textColor = .black
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let quantityLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        label.textColor = .darkGray
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let ltpLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        label.textColor = .black
        label.textAlignment = .right
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let pnlLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        label.textAlignment = .right
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        contentView.addSubview(symbolLabel)
        contentView.addSubview(quantityLabel)
        contentView.addSubview(ltpLabel)
        contentView.addSubview(pnlLabel)
        
        NSLayoutConstraint.activate([
            contentView.heightAnchor.constraint(equalToConstant: 70),
            
            symbolLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            symbolLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            
            quantityLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            quantityLabel.topAnchor.constraint(equalTo: symbolLabel.bottomAnchor, constant: 4),
            quantityLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12),
            
            ltpLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            ltpLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            ltpLabel.leadingAnchor.constraint(greaterThanOrEqualTo: symbolLabel.trailingAnchor, constant: 16),
            
            pnlLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            pnlLabel.topAnchor.constraint(equalTo: ltpLabel.bottomAnchor, constant: 4),
            pnlLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12),
            pnlLabel.leadingAnchor.constraint(greaterThanOrEqualTo: quantityLabel.trailingAnchor, constant: 16)
        ])
    }
    
    func configure(with holding: Holding) {
        symbolLabel.text = holding.symbol
        quantityLabel.text = "Qty: \(holding.quantity)"
        ltpLabel.text = "LTP: ₹\(String(format: "%.2f", holding.ltp))"
        
        let pnlText = "P&L: ₹\(String(format: "%.2f", holding.totalPnl))"
        pnlLabel.text = pnlText
        
        if holding.totalPnl >= 0 {
            pnlLabel.textColor = UIColor.systemGreen
        } else {
            pnlLabel.textColor = UIColor.systemRed
        }
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        symbolLabel.text = nil
        quantityLabel.text = nil
        ltpLabel.text = nil
        pnlLabel.text = nil
    }
} 