//
//  SM2Engine.swift
//  Recall
//
//  Created by Filbert Naldo Wijaya on 03/09/26.
//

import Foundation

struct SM2Result {
    let easeFactor: Double
    let interval: Int
    let repetitions: Int
    let nextReviewDate: Date
}

struct SM2Engine {
    static func schedule(
        quality: Int,
        easeFactor: Double,
        interval: Int,
        repetitions: Int,
        reviewedAt: Date = .now
    ) -> SM2Result {
        let newRepetitions: Int
        let newInterval: Int
        
        if quality < 3 {
            newRepetitions = 0
            newInterval = 1
        } else {
            newRepetitions = repetitions + 1
            switch newRepetitions {
            case 1:
                newInterval = 1
            case 2:
                newInterval = 6
            default:
                newInterval = Int((Double(interval) * easeFactor).rounded())
            }
        }
        
        let q = Double(quality)
        let rawEaseFactor = easeFactor + (0.1 - (5 - q) * (0.08 + (5 - q) * 0.02))
        let newEaseFactor = max(1.3, rawEaseFactor)
        
        let nextReviewDate = Calendar.current.date(byAdding: .day, value: newInterval, to: reviewedAt) ?? reviewedAt
        
        return SM2Result(
            easeFactor: newEaseFactor, interval: newInterval, repetitions: newRepetitions, nextReviewDate: nextReviewDate
        )
    }
}
