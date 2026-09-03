//
//  ReviewLog.swift
//  Recall
//
//  Created by Filbert Naldo Wijaya on 03/09/26.
//

import Foundation
import SwiftData

@Model
final class ReviewLog {
    var date: Date
    var quality: Int
    var wasCorrect: Bool
    
    var card: Flashcard?
    
    init(quality: Int, card: Flashcard? = nil){
        self.date = .now
        self.quality = quality
        self.wasCorrect = quality >= 3
        self.card = card
    }
}
