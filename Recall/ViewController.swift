//
//  ViewController.swift
//  Recall
//
//  Created by Filbert Naldo Wijaya on 03/09/26.
//

import UIKit

class ViewController: UIViewController {

    private let createCardButton = UIButton(type: .system)
    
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
        view.addSubview(createCardButton)
        
        NSLayoutConstraint.activate([
            createCardButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            createCardButton.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    @objc private func createCardTapped() {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        let createCardVC = CreateCardViewController()
        createCardVC.viewModel = CreateCardViewModel(dictionaryService: appDelegate.dictionaryService, cardRepository: appDelegate.cardRepository)
        navigationController?.pushViewController(createCardVC, animated: true)
    }
}

