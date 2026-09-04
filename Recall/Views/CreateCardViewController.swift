//
//  CreateCardViewController.swift
//  Recall
//
//  Created by Filbert Naldo Wijaya on 04/09/26.
//

import UIKit

final class CreateCardViewController: UIViewController {
    private let frontTextField = UITextField()
    private let fetchButton = UIButton(type: .system)
    private let backTextView = UITextView()
    private let saveButton = UIButton(type: .system)
    private let loadingIndicator = UIActivityIndicatorView(style: .medium)
    private let errorLabel = UILabel()
    
    var viewModel: CreateCardViewModel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "New card"
        view.backgroundColor = .systemBackground
        setupViews()
        setupConstraints()
        viewModel.onStateChange = { [weak self] state in
            self?.render(state)
        }
    }
    
    private func setupViews() {
        frontTextField.placeholder = "Word"
        frontTextField.borderStyle = .roundedRect
        frontTextField.translatesAutoresizingMaskIntoConstraints = false
        
        fetchButton.setTitle("Search", for: .normal)
        fetchButton.addTarget(self, action: #selector(fetchButtonTapped), for: .touchUpInside)
        fetchButton.translatesAutoresizingMaskIntoConstraints = false
        
        backTextView.font = .preferredFont(forTextStyle: .body)
        backTextView.layer.borderWidth = 1
        backTextView.layer.borderColor = UIColor.systemGray4.cgColor
        backTextView.layer.cornerRadius = 8
        backTextView.translatesAutoresizingMaskIntoConstraints = false
        
        saveButton.setTitle("Save", for: .normal)
        saveButton.addTarget(self, action: #selector(saveButtonTapped), for: .touchUpInside)
        saveButton.translatesAutoresizingMaskIntoConstraints = false
        
        loadingIndicator.hidesWhenStopped = true
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        
        errorLabel.textColor = .systemRed
        errorLabel.font = .preferredFont(forTextStyle: .footnote)
        errorLabel.numberOfLines = 0
        errorLabel.isHidden = true
        errorLabel.translatesAutoresizingMaskIntoConstraints = false
        
        [frontTextField, fetchButton, backTextView, saveButton, loadingIndicator, errorLabel].forEach {
            view.addSubview($0)
        }
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            frontTextField.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            frontTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            frontTextField.trailingAnchor.constraint(equalTo: fetchButton.leadingAnchor, constant: -8),
            
            fetchButton.centerYAnchor.constraint(equalTo: frontTextField.centerYAnchor),
            fetchButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            loadingIndicator.topAnchor.constraint(equalTo: frontTextField.bottomAnchor, constant: 12),
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            errorLabel.topAnchor.constraint(equalTo: loadingIndicator.bottomAnchor, constant: 8),
            errorLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            errorLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            backTextView.topAnchor.constraint(equalTo: errorLabel.bottomAnchor, constant: 12),
            backTextView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            backTextView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            backTextView.heightAnchor.constraint(equalToConstant: 200),
            
            saveButton.topAnchor.constraint(equalTo: backTextView.bottomAnchor, constant: 16),
            saveButton.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }
    
    @objc private func fetchButtonTapped() {
        view.endEditing(true)
        viewModel.fetchDefinition(for: frontTextField.text ?? "")
    }
    
    @objc private func saveButtonTapped() {
        do {
            try viewModel.saveCard(front: frontTextField.text ?? "", back: backTextView.text ?? "")
            navigationController?.popViewController(animated: true)
        } catch {
            showError("Front and back can not be empty")
        }
    }
    
    private func render(_ state: CreateCardState) {
        switch state {
        case .idle:
            loadingIndicator.stopAnimating()
            errorLabel.isHidden = true
        case .loading:
            loadingIndicator.startAnimating()
            errorLabel.isHidden = true
        case .loaded(let definition):
            loadingIndicator.stopAnimating()
            errorLabel.isHidden = true
            backTextView.text = definition.formattedForCardBack
        case .failed(let message):
            loadingIndicator.stopAnimating()
            showError(message)
        }
    }
    
    private func showError(_ message: String) {
        errorLabel.text = message
        errorLabel.isHidden = false
    }
}
