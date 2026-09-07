//
//  ReviewViewController.swift
//  Recall
//
//  Created by Filbert Naldo Wijaya on 06/09/26.
//

import UIKit

final class ReviewViewController: UIViewController {
    private let loadingIndicator = UIActivityIndicatorView(style: .large)
    private let statusLabel = UILabel()
    private let wordLabel = UILabel()
    private let answerLabel = UILabel()
    private let revealButton = UIButton(type: .system)
    private let correctButton = UIButton(type: .system)
    private let incorrectButton = UIButton(type: .system)
    
    var viewModel: ReviewViewModel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Review"
        view.backgroundColor = .systemBackground
        setupViews()
        setupConstraints()
        viewModel.onStateChange = { [weak self] state in
            self?.render(state)
        }
        viewModel.loadDueCards()
    }
    
    private func setupViews() {
        loadingIndicator.hidesWhenStopped = true
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        
        statusLabel.font = .preferredFont(forTextStyle: .title2)
        statusLabel.textAlignment = .center
        statusLabel.numberOfLines = 0
        statusLabel.isHidden = true
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        
        wordLabel.font = .preferredFont(forTextStyle: .largeTitle)
        wordLabel.textAlignment = .center
        wordLabel.numberOfLines = 0
        wordLabel.translatesAutoresizingMaskIntoConstraints = false
        
        answerLabel.font = .preferredFont(forTextStyle: .body)
        answerLabel.textAlignment = .center
        answerLabel.numberOfLines = 0
        answerLabel.isHidden = true
        answerLabel.translatesAutoresizingMaskIntoConstraints = false
        
        revealButton.setTitle("Show Answer", for: .normal)
        revealButton.addTarget(self, action: #selector(revealButtonTapped), for: .touchUpInside)
        revealButton.translatesAutoresizingMaskIntoConstraints = false
        
        correctButton.setTitle("Correct", for: .normal)
        correctButton.addTarget(self, action: #selector(correctButtonTapped), for: .touchUpInside)
        correctButton.isHidden = true
        correctButton.translatesAutoresizingMaskIntoConstraints = false
        
        incorrectButton.setTitle("Incorrect", for: .normal)
        incorrectButton.addTarget(self, action: #selector(incorrectButtonTapped), for: .touchUpInside)
        incorrectButton.setTitleColor(.systemRed, for: .normal)
        incorrectButton.isHidden = true
        incorrectButton.translatesAutoresizingMaskIntoConstraints = false
        
        [loadingIndicator, statusLabel, wordLabel, answerLabel, revealButton, correctButton, incorrectButton] .forEach {
            view.addSubview($0)
        }
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            statusLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            statusLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        
            wordLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            wordLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            wordLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            
            answerLabel.topAnchor.constraint(equalTo: wordLabel.bottomAnchor, constant: 24),
            answerLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            answerLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            
            revealButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40),
            revealButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            incorrectButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40),
            incorrectButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            
            correctButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40),
            correctButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40)
        ])
    }
    
    @objc private func revealButtonTapped() {
        viewModel.revealAnswer()
    }
    
    @objc private func correctButtonTapped() {
        viewModel.submitReview(wasCorrect: true)
    }
    
    @objc private func incorrectButtonTapped() {
        viewModel.submitReview(wasCorrect: false)
    }
    
    private func render(_ state: ReviewState) {
        loadingIndicator.stopAnimating()
        statusLabel.isHidden = true
        wordLabel.isHidden = false
        revealButton.isHidden = true
        answerLabel.isHidden = true
        correctButton.isHidden = true
        incorrectButton.isHidden = true
        
        switch state {
        case .loading:
            wordLabel.isHidden = true
            loadingIndicator.startAnimating()
        
        case .showingFront(let card):
            wordLabel.text = card.front
            revealButton.isHidden = false
            
        case .showingBack(let card):
            wordLabel.text = card.front
            answerLabel.text = card.back
            answerLabel.isHidden = false
            correctButton.isHidden = false
            incorrectButton.isHidden = false
            
        case .empty:
            wordLabel.isHidden = true
            statusLabel.text = "No cards in review"
            statusLabel.isHidden = false
            
        case .finished:
            wordLabel.isHidden = true
            statusLabel.text = "Review complete!"
            statusLabel.isHidden = false
        }
    }
}
