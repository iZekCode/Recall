//
//  MainViewModel.swift
//  Recall
//
//  Created by Filbert Naldo Wijaya on 08/09/26.
//

import Foundation

enum HomeState {
    case loading
    case loaded(HomeStats)
    case failed(String)
}

@MainActor
final class MainViewModel {
    private let cardRepository: CardRepositoryProtocol
    private let recentLimit: Int
    
    var onStateChange: ((HomeState) -> Void)?
    
    private(set) var state: HomeState = .loading {
        didSet { onStateChange?(state) }
    }
    
    init(cardRepository: CardRepositoryProtocol, recentLimit: Int = 5) {
        self.cardRepository = cardRepository
        self.recentLimit = recentLimit
    }
    
    func load() {
        do {
            let stats = try cardRepository.fetchHomeStats(recentLimit: recentLimit)
            state = .loaded(stats)
        } catch {
            state = .failed("Failed to load your cards")
        }
    }
    
    func deleteCard(_ card: Flashcard) {
        do {
            try cardRepository.deleteCard(card)
            load()
        } catch {
            state = .failed("Failed to delete card")
        }
    }
}
