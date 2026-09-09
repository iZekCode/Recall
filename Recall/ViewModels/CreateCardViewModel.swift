//
//  CreateCardViewModel.swift
//  Recall
//
//  Created by Filbert Naldo Wijaya on 04/09/26.
//

import Foundation

enum CardFormMode {
    case create
    case edit(Flashcard)
}

enum CreateCardState {
    case idle
    case loading
    case loaded(WordDefinition)
    case failed(String)
}

enum CreateCardError: Error {
    case emptyFields
}

@MainActor
final class CreateCardViewModel {
    private let dictionaryService: DictionaryServiceProtocol
    private let cardRepository: CardRepositoryProtocol
    private let mode: CardFormMode
    
    // binding ke ViewController
    var onStateChange: ((CreateCardState) -> Void)?
    
    // hanya ViewModel yang boleh ubah state
    private(set) var state: CreateCardState = .idle {
        didSet { onStateChange?(state) }
    }
    
    init(dictionaryService: DictionaryServiceProtocol, cardRepository: CardRepositoryProtocol, mode: CardFormMode = .create) {
        self.dictionaryService = dictionaryService
        self.cardRepository = cardRepository
        self.mode = mode
    }
    
    var editingCard: Flashcard? {
        if case .edit(let card) = mode { return card }
        return nil
    }
    
    func fetchDefinition(for word: String) {
        let trimmed = word.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            state = .failed("Word cannot be empty")
            return
        }
        
        state = .loading
        
        Task {
            do {
                let definition = try await dictionaryService.fetchDefinition(for: trimmed)
                state = .loaded(definition)
            } catch DictionaryServiceError.wordNotFound {
                state = .failed("Word not found")
            } catch {
                state = .failed("Failed to fetch definition")
            }
        }
    }
    
    func saveCard(front: String, back: String) throws {
        let trimmedFront = front.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedBack = back.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedFront.isEmpty, !trimmedBack.isEmpty else {
            throw CreateCardError.emptyFields
        }
        
        switch mode {
        case .create:
            try cardRepository.saveNewCard(front: trimmedFront, back: trimmedBack)
        case .edit(let card):
            try cardRepository.updateCard(card, front: trimmedFront, back: trimmedBack)
        }
    }
}
