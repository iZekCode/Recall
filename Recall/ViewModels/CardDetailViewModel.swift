//
//  CardDetailViewModel.swift
//  Recall
//
//  Created by Filbert Naldo Wijaya on 10/09/26.
//

import Foundation

struct ReviewLogItem {
    let dateText: String
    let wasCorrect: Bool
}

@MainActor
final class CardDetailViewModel {
    private let card: Flashcard
    
    private static let logDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()
    
    private static let relativeFormatter: RelativeDateTimeFormatter = {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter
    }()
    
    init(card: Flashcard) {
        self.card = card
    }
    
    var editingCard: Flashcard { card }
    
    var front: String { card.front }
    var back: String { card.back }
    
    var nextReviewText: String {
        guard card.nextReviewDate > .now else { return "Due now" }
        return Self.relativeFormatter.localizedString(for: card.nextReviewDate, relativeTo: .now)
    }
    
    var reviewCountText: String {
        "\(card.reviewLogs.count)"
    }
    
    var logItems: [ReviewLogItem] {
        card.reviewLogs
            .sorted { $0.date > $1.date }
            .map {
                ReviewLogItem(
                    dateText: Self.logDateFormatter.string(from: $0.date),
                    wasCorrect: $0.wasCorrect
                )
            }
    }
}
