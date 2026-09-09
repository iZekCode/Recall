//
//  CreateCardViewController.swift
//  Recall
//
//  Created by Filbert Naldo Wijaya on 04/09/26.
//

import UIKit

final class CreateCardViewController: UIViewController {
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    
    private let wordLabel = UILabel()
    private let fieldContainer = UIView()
    private let frontTextField = UITextField()
    private let fetchButton = UIButton(type: .system)
    
    private let previewLabel = UILabel()
    private let previewCard = ReviewCardView()
    
    private let definitionLabel = UILabel()
    private let backTextView = UITextView()
    private let backPlaceholderLabel = UILabel()
    
    private let saveButton = UIButton(type: .system)
    private let errorLabel = UILabel()
    
    private var saveButtonBottomConstraint: NSLayoutConstraint!
    
    var viewModel: CreateCardViewModel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupViews()
        setupConstraints()
        setupKeyboardHandling()
        previewCard.configureForPreview()
        applyMode()
        updateSaveButtonState()
        viewModel.onStateChange = { [weak self] state in
            self?.render(state)
        }
    }
    
    private func setupViews() {
        scrollView.keyboardDismissMode = .interactive
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        wordLabel.text = "WORD"
        wordLabel.font = .systemFont(ofSize: 13, weight: .semibold)
        wordLabel.textColor = .secondaryLabel
        wordLabel.translatesAutoresizingMaskIntoConstraints = false
        
        fieldContainer.backgroundColor = .secondarySystemBackground
        fieldContainer.layer.cornerRadius = 16
        fieldContainer.translatesAutoresizingMaskIntoConstraints = false
        
        frontTextField.placeholder = "Type word"
        frontTextField.font = .systemFont(ofSize: 17, weight: .medium)
        frontTextField.borderStyle = .none
        frontTextField.autocapitalizationType = .none
        frontTextField.autocorrectionType = .no
        frontTextField.returnKeyType = .search
        frontTextField.delegate = self
        frontTextField.addTarget(self, action: #selector(frontTextChanged), for: .editingChanged)
        frontTextField.translatesAutoresizingMaskIntoConstraints = false
        
        var fetchConfig = UIButton.Configuration.filled()
        fetchConfig.image = UIImage(systemName: "magnifyingglass")
        fetchConfig.baseForegroundColor = .white
        fetchConfig.baseBackgroundColor = .systemBlue
        fetchConfig.cornerStyle = .capsule
        fetchConfig.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(pointSize: 16, weight: .semibold)
        fetchButton.configuration = fetchConfig
        fetchButton.addTarget(self, action: #selector(fetchButtonTapped), for: .touchUpInside)
        fetchButton.translatesAutoresizingMaskIntoConstraints = false
        
        previewLabel.text = "PREVIEW"
        previewLabel.font = .systemFont(ofSize: 13, weight: .semibold)
        previewLabel.textColor = .secondaryLabel
        previewLabel.translatesAutoresizingMaskIntoConstraints = false
        
        previewCard.translatesAutoresizingMaskIntoConstraints = false
        
        definitionLabel.text = "DEFINITION"
        definitionLabel.font = .systemFont(ofSize: 13, weight: .semibold)
        definitionLabel.textColor = .secondaryLabel
        definitionLabel.translatesAutoresizingMaskIntoConstraints = false
        
        backTextView.font = .systemFont(ofSize: 16, weight: .regular)
        backTextView.backgroundColor = .secondarySystemBackground
        backTextView.layer.cornerRadius = 16
        backTextView.textContainerInset = UIEdgeInsets(top: 14, left: 12, bottom: 14, right: 12)
        backTextView.isScrollEnabled = false
        backTextView.delegate = self
        backTextView.translatesAutoresizingMaskIntoConstraints = false
        
        backPlaceholderLabel.text = "Search a word, or write your own definition"
        backPlaceholderLabel.font = .systemFont(ofSize: 16, weight: .regular)
        backPlaceholderLabel.textColor = .tertiaryLabel
        backPlaceholderLabel.numberOfLines = 0
        backPlaceholderLabel.translatesAutoresizingMaskIntoConstraints = false
        
        errorLabel.textColor = .systemRed
        errorLabel.font = .systemFont(ofSize: 13, weight: .medium)
        errorLabel.numberOfLines = 0
        errorLabel.isHidden = true
        errorLabel.translatesAutoresizingMaskIntoConstraints = false
        
        var saveConfig = UIButton.Configuration.filled()
        saveConfig.title = "Save card"
        saveConfig.baseForegroundColor = .white
        saveConfig.baseBackgroundColor = .systemGreen
        saveConfig.cornerStyle = .capsule
        saveConfig.contentInsets = NSDirectionalEdgeInsets(top: 16, leading: 24, bottom: 16, trailing: 24)
        saveButton.configuration = saveConfig
        saveButton.addTarget(self, action: #selector(saveButtonTapped), for: .touchUpInside)
        saveButton.translatesAutoresizingMaskIntoConstraints = false
        
        fieldContainer.addSubview(frontTextField)
        fieldContainer.addSubview(fetchButton)
        backTextView.addSubview(backPlaceholderLabel)
        
        [wordLabel, fieldContainer, previewLabel, previewCard, definitionLabel, backTextView, errorLabel].forEach {
            contentView.addSubview($0)
        }
        view.addSubview(saveButton)
    }
    
    private func setupConstraints() {
        saveButtonBottomConstraint = saveButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: saveButton.topAnchor, constant: -12),
            
            contentView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),
            
            wordLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            wordLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            
            fieldContainer.topAnchor.constraint(equalTo: wordLabel.bottomAnchor, constant: 8),
            fieldContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            fieldContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            fieldContainer.heightAnchor.constraint(equalToConstant: 56),
            
            frontTextField.leadingAnchor.constraint(equalTo: fieldContainer.leadingAnchor, constant: 16),
            frontTextField.centerYAnchor.constraint(equalTo: fieldContainer.centerYAnchor),
            frontTextField.trailingAnchor.constraint(equalTo: fetchButton.leadingAnchor, constant: -8),
            
            fetchButton.trailingAnchor.constraint(equalTo: fieldContainer.trailingAnchor, constant: -8),
            fetchButton.centerYAnchor.constraint(equalTo: fieldContainer.centerYAnchor),
            fetchButton.widthAnchor.constraint(equalToConstant: 40),
            fetchButton.heightAnchor.constraint(equalToConstant: 40),
            
            definitionLabel.topAnchor.constraint(equalTo: fieldContainer.bottomAnchor, constant: 24),
            definitionLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            
            backTextView.topAnchor.constraint(equalTo: definitionLabel.bottomAnchor, constant: 8),
            backTextView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            backTextView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            backTextView.heightAnchor.constraint(greaterThanOrEqualToConstant: 110),
            
            backPlaceholderLabel.topAnchor.constraint(equalTo: backTextView.topAnchor, constant: 14),
            backPlaceholderLabel.leadingAnchor.constraint(equalTo: backTextView.leadingAnchor, constant: 17),
            backPlaceholderLabel.trailingAnchor.constraint(equalTo: backTextView.trailingAnchor, constant: -17),
            
            previewLabel.topAnchor.constraint(equalTo: backTextView.bottomAnchor, constant: 20),
            previewLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            
            previewCard.topAnchor.constraint(equalTo: previewLabel.bottomAnchor, constant: 8),
            previewCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            previewCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            previewCard.heightAnchor.constraint(equalTo: previewCard.widthAnchor, multiplier: 1.35),
            previewCard.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20),
            
            errorLabel.topAnchor.constraint(equalTo: backTextView.bottomAnchor, constant: 10),
            errorLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            errorLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            
            saveButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            saveButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            saveButtonBottomConstraint
        ])
    }
    
    private func applyMode() {
        guard let card = viewModel.editingCard else {
            title = "New card"
            return
        }
        title = "Edit card"
        saveButton.configuration?.title = "Save changes"
        frontTextField.text = card.front
        backTextView.text = card.back
        backPlaceholderLabel.isHidden = true
        previewCard.updateFront(card.front)
        previewCard.updateBack(card.back)
    }
    
    private func setupKeyboardHandling() {
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillChange), name: UIResponder.keyboardWillChangeFrameNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide), name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    @objc private func keyboardWillChange(_ notification: Notification) {
        guard let frame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        let overlap = view.bounds.height - view.safeAreaInsets.bottom - frame.minY
        saveButtonBottomConstraint.constant = -16 - max(0, overlap)
        UIView.animate(withDuration: 0.25) { self.view.layoutIfNeeded() }
    }

    @objc private func keyboardWillHide() {
        saveButtonBottomConstraint.constant = -16
        UIView.animate(withDuration: 0.25) { self.view.layoutIfNeeded() }
    }
    
    @objc private func frontTextChanged() {
        previewCard.updateFront(frontTextField.text ?? "")
        errorLabel.isHidden = true
        updateSaveButtonState()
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
    
    private func updateSaveButtonState() {
        let hasFront = !(frontTextField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let hasBack = !(backTextView.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        saveButton.isEnabled = hasFront && hasBack
        saveButton.configuration?.baseBackgroundColor = saveButton.isEnabled ? .systemGreen : .systemGray4
    }
    
    private func setLoading(_ isLoading: Bool) {
        fetchButton.configuration?.showsActivityIndicator = isLoading
        fetchButton.isEnabled = !isLoading
    }
    
    private func render(_ state: CreateCardState) {
        switch state {
        case .idle:
            setLoading(false)
            errorLabel.isHidden = true
        case .loading:
            setLoading(true)
            errorLabel.isHidden = true
        case .loaded(let definition):
            setLoading(false)
            errorLabel.isHidden = true
            backTextView.text = definition.formattedForCardBack
            backPlaceholderLabel.isHidden = true
            previewCard.updateBack(backTextView.text)
            updateSaveButtonState()
        case .failed(let message):
            setLoading(false)
            showError(message)
        }
    }
    
    private func showError(_ message: String) {
        errorLabel.text = message
        errorLabel.isHidden = false
    }
}

extension CreateCardViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        fetchButtonTapped()
        return true
    }
}

extension CreateCardViewController: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        backPlaceholderLabel.isHidden = !textView.text.isEmpty
        previewCard.updateBack(textView.text)
        updateSaveButtonState()
    }
}
