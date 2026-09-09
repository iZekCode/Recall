//
//  CardCell.swift
//  Recall
//
//  Created by Filbert Naldo Wijaya on 08/09/26.
//

import UIKit

final class CardCell: UITableViewCell {
    static let reuseIdentifier = "CardCell"
    
    private let dueDot = UIView()
    private let frontLabel = UILabel()
    private let backLabel = UILabel()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: .default, reuseIdentifier: reuseIdentifier)
        setupViews()
        setupConstraints()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupViews() {
        accessoryType = .disclosureIndicator
        
        dueDot.backgroundColor = .systemBlue
        dueDot.layer.cornerRadius = 4
        dueDot.translatesAutoresizingMaskIntoConstraints = false
        
        frontLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        frontLabel.numberOfLines = 1
        frontLabel.translatesAutoresizingMaskIntoConstraints = false
        
        backLabel.font = .systemFont(ofSize: 14, weight: .regular)
        backLabel.textColor = .secondaryLabel
        backLabel.numberOfLines = 1
        backLabel.translatesAutoresizingMaskIntoConstraints = false
        
        [dueDot, frontLabel, backLabel].forEach {
            contentView.addSubview($0)
        }
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            dueDot.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            dueDot.centerYAnchor.constraint(equalTo: frontLabel.centerYAnchor),
            dueDot.widthAnchor.constraint(equalToConstant: 8),
            dueDot.heightAnchor.constraint(equalToConstant: 8),
            
            frontLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            frontLabel.leadingAnchor.constraint(equalTo: dueDot.trailingAnchor, constant: 10),
            frontLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            
            backLabel.topAnchor.constraint(equalTo: frontLabel.bottomAnchor, constant: 3),
            backLabel.leadingAnchor.constraint(equalTo: frontLabel.leadingAnchor),
            backLabel.trailingAnchor.constraint(equalTo: frontLabel.trailingAnchor),
            backLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
    }
    
    func configure(with card: Flashcard) {
        frontLabel.text = card.front
        backLabel.text = card.back
            .replacingOccurrences(of: "\n", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        dueDot.isHidden = card.nextReviewDate > .now
    }
}
