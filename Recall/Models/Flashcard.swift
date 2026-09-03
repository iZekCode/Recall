//
//  Flashcard.swift
//  Recall
//
//  Created by Filbert Naldo Wijaya on 03/09/26.
//

import Foundation
import SwiftData

@Model
final class Flashcard {
    var front: String
    var back: String
    var createdAt: Date
    
    // for algorithm
    var easeFactor: Double
    var interval: Int
    var repetitions: Int
    var nextReviewDate: Date
    
    @Relationship(deleteRule: .cascade, inverse: \ReviewLog.card)
    var reviewLogs: [ReviewLog] = []
    
    init(front: String, back: String){
        self.front = front
        self.back = back
        self.createdAt = .now
        self.easeFactor = 2.5
        self.interval = 0
        self.repetitions = 0
        self.nextReviewDate = .now
    }
}
