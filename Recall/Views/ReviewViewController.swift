//
//  ReviewViewController.swift
//  Recall
//
//  Created by Filbert Naldo Wijaya on 06/09/26.
//

import UIKit

final class ReviewViewController: UIViewController {
    private let cardView = ReviewCardView()
    private let wrongButton = UIButton(type: .system)
    private let flipButton = UIButton(type: .system)
    private let correctButton = UIButton(type: .system)
    private let buttonStack = UIStackView()
    private let emptyLabel = UILabel()
    
    var viewModel: ReviewViewModel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Review"
        view.backgroundColor = .systemBackground
        setupViews()
        setupConstraints()
        bindViewModel()
        viewModel.start()
    }
    
    private func setupViews() {
        cardView.delegate = self
        cardView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(cardView)
        
        configureIconButton(wrongButton, systemName: "xmark", tint: .systemRed, background: .white)
        configureIconButton(flipButton, systemName: "rectangle.2.swap", tint: .label, background: .secondarySystemBackground)
        configureIconButton(correctButton, systemName: "checkmark", tint: .systemGreen, background: .white)
        
        wrongButton.addTarget(self, action: #selector(wrongTapped), for: .touchUpInside)
        flipButton.addTarget(self, action: #selector(flipTapped), for: .touchUpInside)
        correctButton.addTarget(self, action: #selector(correctTapped), for: .touchUpInside)
        
        buttonStack.axis = .horizontal
        buttonStack.distribution = .equalCentering
        buttonStack.alignment = .center
        buttonStack.translatesAutoresizingMaskIntoConstraints = false
        [wrongButton, flipButton, correctButton].forEach { buttonStack.addArrangedSubview($0) }
        view.addSubview(buttonStack)
        
        emptyLabel.text = "No cards due for review"
        emptyLabel.font = .preferredFont(forTextStyle: .body)
        emptyLabel.textColor = .secondaryLabel
        emptyLabel.textAlignment = .center
        emptyLabel.isHidden = true
        emptyLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(emptyLabel)
    }
    
    private func configureIconButton(_ button: UIButton, systemName: String, tint: UIColor, background: UIColor) {
        var config = UIButton.Configuration.filled()
        config.image = UIImage(systemName: systemName)
        config.baseForegroundColor = tint
        config.baseBackgroundColor = background
        config.cornerStyle = .capsule
        config.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(pointSize: 22, weight: .semibold)
        button.configuration = config
        button.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            button.widthAnchor.constraint(equalToConstant: 64),
            button.heightAnchor.constraint(equalToConstant: 64)
        ])
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            cardView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            cardView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            cardView.bottomAnchor.constraint(equalTo: buttonStack.topAnchor, constant: -32),
            
            buttonStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            buttonStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            buttonStack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            
            emptyLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    private func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            self?.render(state)
        }
    }
    
    private func render(_ state: ReviewState) {
        switch state {
        case .loading:
            break
        
        case .reviewing(let cardState):
            emptyLabel.isHidden = true
            cardView.isHidden = false
            buttonStack.isHidden = false
            cardView.configure(
                front: cardState.card.front,
                back: cardState.card.back,
                index: cardState.currentIndex,
                total: cardState.totalCount)
            
        case .empty:
            cardView.isHidden = true
            buttonStack.isHidden = true
            emptyLabel.isHidden = false
            
        case .finished:
            navigationController?.popViewController(animated: true)
        }
    }
    
    @objc private func wrongTapped() {
        cardView.animateSwipe(direction: .left) { [weak self] in
            self?.viewModel.submitReview(isCorrect: false)
        }
    }
    
    @objc private func correctTapped() {
        cardView.animateSwipe(direction: .right) { [weak self] in
            self?.viewModel.submitReview(isCorrect: true)
        }
    }
    
    @objc private func flipTapped() {
        cardView.flip()
    }
}

extension ReviewViewController: ReviewCardViewDelegate {
    func reviewCardView(_ cardView: ReviewCardView, didSwipe direction: ReviewSwipeDirection) {
        viewModel.submitReview(isCorrect: direction == .right)
    }
}
