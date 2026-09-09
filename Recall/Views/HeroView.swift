//
//  HeroView.swift
//  Recall
//
//  Created by Filbert Naldo Wijaya on 09/09/26.
//

import UIKit

enum HeroMode {
    case due(Int)
    case caughtUp
    case empty
}


final class HeroView: UIView {
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let actionButton = UIButton(type: .system)
    
    var onPrimaryTap: (() -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
        setupConstraints()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupViews() {
        backgroundColor = .secondarySystemBackground
        layer.cornerRadius = 20
        
        titleLabel.font = .systemFont(ofSize: 28, weight: .bold)
        titleLabel.textColor = .label
        titleLabel.numberOfLines = 0
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        subtitleLabel.font = .systemFont(ofSize: 15, weight: .regular)
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.numberOfLines = 0
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        var config = UIButton.Configuration.filled()
        config.baseForegroundColor = .white
        config.baseBackgroundColor = .systemBlue
        config.cornerStyle = .capsule
        config.contentInsets = NSDirectionalEdgeInsets(top: 14, leading: 24, bottom: 14, trailing: 24)
        actionButton.configuration = config
        actionButton.addTarget(self, action: #selector(actionTapped), for: .touchUpInside)
        actionButton.translatesAutoresizingMaskIntoConstraints = false
        
        [titleLabel, subtitleLabel, actionButton].forEach { addSubview($0) }
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: topAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 6),
            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            
            actionButton.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 18),
            actionButton.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            actionButton.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            actionButton.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -20)
        ])
    }
    
    @objc private func actionTapped() {
        onPrimaryTap?()
    }
    
    func configure(_ mode: HeroMode) {
        switch mode {
        case .due(let count):
            titleLabel.text = count == 1 ? "1 card due today" : "\(count) cards due today"
            subtitleLabel.text = "A few minutes now beats an hour later."
            actionButton.configuration?.title = "Start review"
            actionButton.configuration?.baseBackgroundColor = .systemBlue
        case .caughtUp:
            titleLabel.text = "All caught up"
            subtitleLabel.text = "Nothing due right now. Check back tomorrow."
            actionButton.configuration?.title = "Add new card"
            actionButton.configuration?.baseBackgroundColor = .systemGreen
        case .empty:
            titleLabel.text = "No cards yet"
            subtitleLabel.text = "Create your first card to start reviewing."
            actionButton.configuration?.title = "Create your first card"
            actionButton.configuration?.baseBackgroundColor = .systemGreen
        }
    }
}
