//
//  CardDetailViewController.swift
//  Recall
//
//  Created by Filbert Naldo Wijaya on 10/09/26.
//

import UIKit

final class CardDetailViewController: UIViewController {
    private enum Section: Int, CaseIterable {
        case schedule
        case history
    }
    
    private static let rowIdentifier = "DetailRow"
    
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let headerContainer = UIView()
    private let cardView = ReviewCardView()
    
    private var logItems: [ReviewLogItem] = []
    
    var viewModel: CardDetailViewModel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .edit,
            target: self,
            action: #selector(editTapped)
        )
        setupTableView()
        setupHeader()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refresh()
    }
    
    private func setupTableView() {
        tableView.dataSource = self
        tableView.delegate = self
        tableView.allowsSelection = false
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
        cardView.translatesAutoresizingMaskIntoConstraints = false
        headerContainer.addSubview(cardView)
        
        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: headerContainer.topAnchor, constant: 12),
            cardView.leadingAnchor.constraint(equalTo: headerContainer.leadingAnchor, constant: 20),
            cardView.trailingAnchor.constraint(equalTo: headerContainer.trailingAnchor, constant: -20),
            cardView.bottomAnchor.constraint(equalTo: headerContainer.bottomAnchor, constant: -12),
            cardView.heightAnchor.constraint(equalTo: cardView.widthAnchor, multiplier: 1.35),
        ])
        
        tableView.tableHeaderView = headerContainer
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        guard let  header = tableView.tableHeaderView else { return }
        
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
    
    private func refresh() {
        title = viewModel.front
        cardView.configureForPreview()
        cardView.updateFront(viewModel.front)
        cardView.updateBack(viewModel.back)
        logItems = viewModel.logItems
        tableView.reloadData()
    }
    
    @objc private func editTapped() {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        let editVC = CreateCardViewController()
        editVC.viewModel = CreateCardViewModel(
            dictionaryService: appDelegate.dictionaryService,
            cardRepository: appDelegate.cardRepository,
            mode: .edit(viewModel.editingCard)
        )
        navigationController?.pushViewController(editVC, animated: true)
    }
}

extension CardDetailViewController: UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        Section.allCases.count
    }
    
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        switch Section(rawValue: section) {
        case .schedule: return "SCHEDULE"
        case .history: return "HISTORY"
        case .none: return nil
        }
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch Section(rawValue: section) {
        case .schedule: return 2
        case .history: return max(logItems.count, 1)
        case .none: return 0
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: Self.rowIdentifier)
            ?? UITableViewCell(style: .value1, reuseIdentifier: Self.rowIdentifier)
        
        var content = UIListContentConfiguration.valueCell()
        
        switch Section(rawValue: indexPath.section) {
        case .schedule:
            if indexPath.row == 0 {
                content.text = "Next review"
                content.secondaryText = viewModel.nextReviewText
            } else {
                content.text = "Reviews"
                content.secondaryText = viewModel.reviewCountText
            }
        case .history:
            guard !logItems.isEmpty else {
                content = UIListContentConfiguration.cell()
                content.text = "Not reviewed yet"
                content.textProperties.color = .secondaryLabel
                break
            }
            let item = logItems[indexPath.row]
            content.text = item.dateText
            content.secondaryText = item.wasCorrect ? "Correct" : "Incorrect"
            content.secondaryTextProperties.color = item.wasCorrect ? .systemGreen : .systemRed
        case .none:
            break
        }
        
        cell.contentConfiguration = content
        return cell
    }
}

extension CardDetailViewController: UITableViewDelegate {}
