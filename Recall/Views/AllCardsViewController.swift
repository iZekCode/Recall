//
//  AllCardsViewController.swift
//  Recall
//
//  Created by Filbert Naldo Wijaya on 09/09/26.
//

import UIKit

final class AllCardsViewController: UIViewController {
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let searchController = UISearchController(searchResultsController: nil)
    private let emptyLabel = UILabel()
    
    private var cards: [Flashcard] = []
    
    var viewModel: AllCardsViewModel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "All cards"
        view.backgroundColor = .systemBackground
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(createCardTapped)
        )
        setupSearch()
        setupTableView()
        viewModel.onStateChange = { [weak self] state in
            self?.render(state)
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        viewModel.load()
    }
    
    private func setupSearch() {
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search cards"
        searchController.searchBar.autocapitalizationType = .none
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
        definesPresentationContext = true
    }
    
    private func setupTableView() {
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(CardCell.self, forCellReuseIdentifier: CardCell.reuseIdentifier)
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 64
        tableView.backgroundColor = .systemBackground
        tableView.keyboardDismissMode = .onDrag
        tableView.translatesAutoresizingMaskIntoConstraints = false
        
        emptyLabel.font = .systemFont(ofSize: 15, weight: .regular)
        emptyLabel.textColor = .secondaryLabel
        emptyLabel.textAlignment = .center
        emptyLabel.numberOfLines = 0
        
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func render(_ state: AllCardsState) {
        switch state {
        case .loaded(let cards):
            self.cards = cards
            emptyLabel.text = viewModel.isSearching
                ? "No cards match your search."
                : "No cards yet. Tap + to create one."
            tableView.backgroundView = cards.isEmpty ? emptyLabel : nil
            tableView.reloadData()
        case .failed(let message):
            let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
        }
    }
    
    @objc private func createCardTapped() {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        let createCardVC = CreateCardViewController()
        createCardVC.viewModel = CreateCardViewModel(
            dictionaryService: appDelegate.dictionaryService,
            cardRepository: appDelegate.cardRepository
        )
        navigationController?.pushViewController(createCardVC, animated: true)
    }
    
    private func editCard(_ card: Flashcard) {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        let editVC = CreateCardViewController()
        editVC.viewModel = CreateCardViewModel(dictionaryService: appDelegate.dictionaryService, cardRepository: appDelegate.cardRepository, mode: .edit(card))
        navigationController?.pushViewController(editVC, animated: true)
    }
}

extension AllCardsViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        viewModel.search(searchController.searchBar.text ?? "")
    }
}

extension AllCardsViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        cards.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: CardCell.reuseIdentifier, for: indexPath) as! CardCell
        cell.configure(with: cards[indexPath.row])
        return cell
    }
}

extension AllCardsViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        editCard(cards[indexPath.row])
    }
    
    func tableView(_ tableView: UITableView,
                   trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let card = cards[indexPath.row]
        let delete = UIContextualAction(style: .destructive, title: "Delete") { [weak self] _, _, completion in
            self?.viewModel.deleteCard(card)
            completion(true)
        }
        return UISwipeActionsConfiguration(actions: [delete])
    }
}
