//
//  ViewController.swift
//  Recall
//
//  Created by Filbert Naldo Wijaya on 03/09/26.
//

import UIKit

class ViewController: UIViewController {
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let headerContainer = UIView()
    private let heroView = HeroView()
    private let totalStatCard = StatCardView()
    private let dueStatCard = StatCardView()
    
    private var recentCards: [Flashcard] = []
    
    var viewModel: MainViewModel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Recall"
        view.backgroundColor = .systemBackground
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(createCardTapped)
        )
        setupTableView()
        setupHeader()
        viewModel.onStateChange = { [weak self] state in
            self?.render(state)
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        viewModel.load()
    }
    
    private func setupTableView() {
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(CardCell.self, forCellReuseIdentifier: CardCell.reuseIdentifier)
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 64
        tableView.backgroundColor = .systemBackground
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func setupHeader() {
        heroView.translatesAutoresizingMaskIntoConstraints = false
        
        let statStack = UIStackView(arrangedSubviews: [totalStatCard, dueStatCard])
        statStack.axis = .horizontal
        statStack.distribution = .fillEqually
        statStack.spacing = 12
        statStack.translatesAutoresizingMaskIntoConstraints = false
        
        totalStatCard.addTarget(self, action: #selector(allCardsTapped), for: .touchUpInside)
        dueStatCard.addTarget(self, action: #selector(reviewTapped), for: .touchUpInside)
        
        headerContainer.addSubview(heroView)
        headerContainer.addSubview(statStack)
        
        NSLayoutConstraint.activate([
            heroView.topAnchor.constraint(equalTo: headerContainer.topAnchor, constant: 8),
            heroView.leadingAnchor.constraint(equalTo: headerContainer.leadingAnchor, constant: 20),
            heroView.trailingAnchor.constraint(equalTo: headerContainer.trailingAnchor, constant: -20),
            
            statStack.topAnchor.constraint(equalTo: heroView.bottomAnchor, constant: 12),
            statStack.leadingAnchor.constraint(equalTo: heroView.leadingAnchor),
            statStack.trailingAnchor.constraint(equalTo: heroView.trailingAnchor),
            statStack.bottomAnchor.constraint(equalTo: headerContainer.bottomAnchor, constant: -8)
        ])
        
        tableView.tableHeaderView = headerContainer
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        guard let header = tableView.tableHeaderView else { return }
        
        let size = header.systemLayoutSizeFitting(
            CGSize(width: tableView.bounds.width, height: 0),
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        )
        
        if header.frame.height != size.height {
            header.frame.size.height = size.height
            tableView.tableHeaderView = header
        }
    }
    
    @objc private func createCardTapped() {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        let createCardVC = CreateCardViewController()
        createCardVC.viewModel = CreateCardViewModel(dictionaryService: appDelegate.dictionaryService, cardRepository: appDelegate.cardRepository)
        navigationController?.pushViewController(createCardVC, animated: true)
    }
    
    @objc private func reviewTapped() {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        let reviewVC = ReviewViewController()
        reviewVC.viewModel = ReviewViewModel(cardRepository: appDelegate.cardRepository)
        navigationController?.pushViewController(reviewVC, animated: true)
    }
    
    @objc private func allCardsTapped() {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        let allCardsVC = AllCardsViewController()
        allCardsVC.viewModel = AllCardsViewModel(cardRepository: appDelegate.cardRepository)
        navigationController?.pushViewController(allCardsVC, animated: true)
    }
    
    private func editCard(_ card: Flashcard) {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        let editVC = CreateCardViewController()
        editVC.viewModel = CreateCardViewModel(dictionaryService: appDelegate.dictionaryService, cardRepository: appDelegate.cardRepository, mode: .edit(card))
        navigationController?.pushViewController(editVC, animated: true)
    }
    
    private func render(_ state: HomeState) {
        switch state {
        case .loading:
            break
            
        case .loaded(let stats):
            recentCards = stats.recentCards
            totalStatCard.configure(value: stats.totalCards, title: "Total cards")
            dueStatCard.configure(value: stats.dueToday, title: "Due today")
            
            let mode: HeroMode
            if stats.totalCards == 0 {
                mode = .empty
            } else if stats.dueToday == 0 {
                mode = .caughtUp
            } else {
                mode = .due(stats.dueToday)
            }
            heroView.configure(mode)
            heroView.onPrimaryTap = { [weak self] in
                switch mode {
                case .due: self?.reviewTapped()
                case .caughtUp, .empty: self?.createCardTapped()
                }
            }
            
            tableView.reloadData()
            view.setNeedsLayout()
        
        case .failed(let message):
            let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
        }
    }
}

extension ViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        recentCards.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: CardCell.reuseIdentifier, for: indexPath) as! CardCell
        cell.configure(with: recentCards[indexPath.row])
        return cell
    }
}

extension ViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        recentCards.isEmpty ? nil : "RECENT CARDS"
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        editCard(recentCards[indexPath.row])
    }
    
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let card = recentCards[indexPath.row]
        let delete = UIContextualAction(style: .destructive, title: "Delete") { [weak self] _, _, completion in
            self?.viewModel.deleteCard(card)
            completion(true)
        }
        return UISwipeActionsConfiguration(actions: [delete])
    }
}

