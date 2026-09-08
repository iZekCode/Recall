//
//  ReviewViewModel.swift
//  Recall
//
//  Created by Filbert Naldo Wijaya on 06/09/26.
//

import Foundation

struct ReviewCardState {
    let card: Flashcard
    let currentIndex: Int
    let totalCount: Int
}

enum ReviewState {
    case loading
    case reviewing(ReviewCardState)
    case empty
    case finished
}

@MainActor
final class ReviewViewModel {
    private let cardRepository: CardRepositoryProtocol
    private var cards: [Flashcard] = []
    private var currentIndex = 0
    
    var onStateChange: ((ReviewState) -> Void)?
    
    init(cardRepository: CardRepositoryProtocol) {
        self.cardRepository = cardRepository
    }
    
    func start() {
        onStateChange?(.loading)
        do {
            cards = try cardRepository.fetchDueCards()
            currentIndex = 0
            emitCurrentState()
        } catch {
            onStateChange?(.empty)
        }
    }
    
    func submitReview(isCorrect: Bool) {
        guard currentIndex < cards.count else { return }
        let card = cards[currentIndex]
        let quality = isCorrect ? 4 : 1
        let result = SM2Engine.schedule(
            quality: quality,
            easeFactor: card.easeFactor,
            interval: card.interval,
            repetitions: card.repetitions
        )
        do {
            try cardRepository.applyReviewResult(result, to: card, quality: quality)
        } catch {
            print("Failed to save review result: \(error)")
        }
        currentIndex += 1
        emitCurrentState()
    }
    
    func emitCurrentState() {
        if cards.isEmpty {
            onStateChange?(.empty)
        } else if currentIndex >= cards.count {
            onStateChange?(.finished)
        } else {
            let state = ReviewCardState(card: cards[currentIndex], currentIndex: currentIndex, totalCount: cards.count)
            onStateChange?(.reviewing(state))
        }
    }
}
