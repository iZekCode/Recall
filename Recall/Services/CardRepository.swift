//
//  CardRepository.swift
//  Recall
//
//  Created by Filbert Naldo Wijaya on 04/09/26.
//

import Foundation
import SwiftData

protocol CardRepositoryProtocol {
    func fetchDueCards() throws -> [Flashcard]
    func fetchAllCards() throws -> [Flashcard]
    func saveNewCard(front: String, back: String) throws
    func updateCard(_ card: Flashcard, front: String, back: String) throws
    func deleteCard(_ card: Flashcard) throws
    func applyReviewResult(_ result: SM2Result, to card: Flashcard, quality: Int) throws
    func fetchHomeStats(recentLimit: Int) throws -> HomeStats
}

final class CardRepository: CardRepositoryProtocol {
    private let modelContext: ModelContext
    
    init (modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    func fetchDueCards() throws -> [Flashcard] {
        let now = Date.now
        let predicate = #Predicate<Flashcard> { $0.nextReviewDate <= now }
        let decriptor = FetchDescriptor<Flashcard>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.nextReviewDate)]
        )
        return try modelContext.fetch(decriptor)
    }
    
    func fetchAllCards() throws -> [Flashcard] {
        let decriptor = FetchDescriptor<Flashcard>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        return try modelContext.fetch(decriptor)
    }
    
    func saveNewCard(front: String, back: String) throws {
        let card = Flashcard(front: front, back: back)
        modelContext.insert(card)
        try modelContext.save()
    }
    
    func updateCard(_ card: Flashcard, front: String, back: String) throws {
        card.front = front
        card.back = back
        try modelContext.save()
    }
    
    func deleteCard(_ card: Flashcard) throws {
        modelContext.delete(card)
        try modelContext.save()
    }
    
    func applyReviewResult(_ result: SM2Result, to card: Flashcard, quality: Int) throws {
        card.easeFactor = result.easeFactor
        card.interval = result.interval
        card.repetitions = result.repetitions
        card.nextReviewDate = result.nextReviewDate
        
        let log = ReviewLog(quality: quality, card: card)
        modelContext.insert(log)
        try modelContext.save()
    }
    
    func fetchHomeStats(recentLimit: Int) throws -> HomeStats {
        let all = try fetchAllCards()
        let due = try fetchDueCards()
        return HomeStats(
            totalCards: all.count,
            dueToday: due.count,
            recentCards: Array(all.prefix(recentLimit))
        )
    }
}
