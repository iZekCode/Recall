//
//  ReviewViewModel.swift
//  Recall
//
//  Created by Filbert Naldo Wijaya on 06/09/26.
//

import Foundation

enum ReviewState {
    case loading
    case showingFront(Flashcard)
    case showingBack(Flashcard)
    case empty
    case finished
}

@MainActor
final class ReviewViewModel {
    private let cardRepository: CardRepositoryProtocol
    private var dueCards: [Flashcard] = []
    
    var onStateChange: ((ReviewState) -> Void)?
    
    private(set) var state: ReviewState = .loading {
        didSet { onStateChange?(state) }
    }
    
    init(cardRepository: CardRepositoryProtocol) {
        self.cardRepository = cardRepository
    }
    
    func loadDueCards() {
        state = .loading
        dueCards = (try? cardRepository.fetchDueCards()) ?? []
        presentCurrentCard()
    }
    
    func revealAnswer() {
        guard case .showingFront(let card) = state else { return }
        state = .showingBack(card)
    }
    
    func submitReview(wasCorrect: Bool) {
        guard case .showingBack(let card) = state else { return }
        
        let result = SM2Engine.schedule(
            quality: wasCorrect ? 4 : 2,
            easeFactor: card.easeFactor,
            interval: card.interval,
            repetitions: card.repetitions
        )
        
        try? cardRepository.applyReviewResult(result, to: card, quality: wasCorrect ? 4 : 2)
        
        dueCards.removeFirst()
        presentCurrentCard()
    }
    
    func presentCurrentCard() {
        guard let firstCard = dueCards.first else {
            if case .loading = state {
                state = .empty // from beginning, there's no due card (prev state = loading)
            } else {
                state = .finished // all due cards have been presented (prev state = showingBack(lastCard))
            }
            return
        }
        state = .showingFront(firstCard)
    }
}
