//
//  AllCardsViewModel.swift
//  Recall
//
//  Created by Filbert Naldo Wijaya on 09/09/26.
//

import Foundation

enum AllCardsState {
    case loaded([Flashcard])
    case failed(String)
}

@MainActor
final class AllCardsViewModel {
    private let cardRepository: CardRepository
    private var allCards: [Flashcard] = []
    private var query: String = ""
    
    var onStateChange: ((AllCardsState) -> Void)?
    
    private(set) var state: AllCardsState = .loaded([]) {
        didSet { onStateChange?(state) }
    }
    
    var isSearching: Bool { !query.isEmpty }
    
    init(cardRepository: CardRepository) {
        self.cardRepository = cardRepository
    }
    
    func load() {
        do {
            allCards = try cardRepository.fetchAllCards()
            emit()
        } catch {
            state = .failed("Failed to load your cards")
        }
    }
    
    func search(_ text: String) {
        query = text.trimmingCharacters(in: .whitespacesAndNewlines)
        emit()
    }
    
    func deleteCard(_ card: Flashcard) {
        do {
            try cardRepository.deleteCard(card)
            load()
        } catch {
            state = .failed("Failed to delete card")
        }
    }
    
    private func emit() {
        guard !query.isEmpty else {
            state = .loaded(allCards)
            return
        }
        state = .loaded(allCards.filter {
            $0.front.localizedCaseInsensitiveContains(query) || $0.back.localizedCaseInsensitiveContains(query)
        })
    }
}
