//
//  ViewController.swift
//  Recall
//
//  Created by Filbert Naldo Wijaya on 03/09/26.
//

import UIKit

class ViewController: UIViewController {

    private let createCardButton = UIButton(type: .system)
    private let reviewButton = UIButton(type: .system)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Recall"
        view.backgroundColor = .systemBackground
        setupViews()
    }
    
    private func setupViews() {
        createCardButton.setTitle("Create new card", for: .normal)
        createCardButton.addTarget(self, action: #selector(createCardTapped), for: .touchUpInside)
        createCardButton.translatesAutoresizingMaskIntoConstraints = false
        
        reviewButton.setTitle("Review cards", for: .normal)
        reviewButton.addTarget(self, action: #selector(reviewButtonTapped), for: .touchUpInside)
        reviewButton.translatesAutoresizingMaskIntoConstraints = false
        
        [createCardButton, reviewButton].forEach {
            view.addSubview($0)
        }
        
        NSLayoutConstraint.activate([
            createCardButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            createCardButton.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -24),
            
            reviewButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            reviewButton.topAnchor.constraint(equalTo: createCardButton.bottomAnchor, constant: 16)
        ])
    }
    
    @objc private func createCardTapped() {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        let createCardVC = CreateCardViewController()
        createCardVC.viewModel = CreateCardViewModel(dictionaryService: appDelegate.dictionaryService, cardRepository: appDelegate.cardRepository)
        navigationController?.pushViewController(createCardVC, animated: true)
    }
    
    @objc private func reviewButtonTapped() {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        let reviewVC = ReviewViewController()
        reviewVC.viewModel = ReviewViewModel(cardRepository: appDelegate.cardRepository)
        navigationController?.pushViewController(reviewVC, animated: true)
    }
}

