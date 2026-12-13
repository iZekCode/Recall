//
//  DemoDataSeeder.swift
//  Recall
//
//  Inserts a fixed set of demo flashcards the first time the app runs on an
//  empty store, so the app has realistic content to show during a demo.
//

import Foundation
import SwiftData

struct DemoDataSeeder {
    /// One past review: how many days ago it happened, the hour of day it was
    /// logged at, and the grade given. The card detail page lists these with a
    /// date and time, so both matter.
    private struct PastReview {
        let daysAgo: Int
        let hour: Int
        let quality: Int
    }

    private struct Seed {
        let front: String
        let partOfSpeech: String
        let definition: String
        let example: String
        let synonyms: [String]

        /// Days until the card is next due. Zero or negative means due today.
        /// Kept equal to `interval` minus the days since the last review, so
        /// the schedule shown on the detail page matches the history below it.
        let dueInDays: Int
        let easeFactor: Double
        let interval: Int
        let repetitions: Int
        /// Days ago the card was created. Always older than its oldest review.
        let createdDaysAgo: Int
        /// Past reviews, oldest first.
        let pastReviews: [PastReview]
    }

    private static let seeds: [Seed] = [
        // MARK: - Due today

        Seed(
            front: "perspicacious",
            partOfSpeech: "adjective",
            definition: "having or showing an ability to notice and understand things that are difficult or not obvious",
            example: "A perspicacious reviewer spotted the flaw the whole team had missed.",
            synonyms: ["astute", "shrewd", "discerning", "sagacious"],
            dueInDays: -2, easeFactor: 2.36, interval: 4, repetitions: 3,
            createdDaysAgo: 24,
            pastReviews: [
                PastReview(daysAgo: 21, hour: 21, quality: 4),
                PastReview(daysAgo: 13, hour: 8, quality: 3),
                PastReview(daysAgo: 6, hour: 22, quality: 4)
            ]
        ),
        Seed(
            front: "recalcitrant",
            partOfSpeech: "adjective",
            definition: "stubbornly refusing to obey rules or follow orders",
            example: "The recalcitrant build server ignored every restart script.",
            synonyms: ["obstinate", "defiant", "intractable", "unruly"],
            dueInDays: -1, easeFactor: 1.96, interval: 1, repetitions: 1,
            createdDaysAgo: 14,
            pastReviews: [
                PastReview(daysAgo: 12, hour: 9, quality: 2),
                PastReview(daysAgo: 8, hour: 20, quality: 1),
                PastReview(daysAgo: 2, hour: 7, quality: 3)
            ]
        ),
        Seed(
            front: "obfuscate",
            partOfSpeech: "verb",
            definition: "to make something more difficult to understand, usually on purpose",
            example: "The report obfuscates the losses by burying them in footnotes.",
            synonyms: ["muddle", "cloud", "obscure", "confuse"],
            dueInDays: 0, easeFactor: 2.5, interval: 1, repetitions: 1,
            createdDaysAgo: 3,
            pastReviews: [
                PastReview(daysAgo: 1, hour: 19, quality: 4)
            ]
        ),
        // Brand new card: due immediately and never reviewed, so the detail
        // page shows its "Not reviewed yet" empty state during the demo.
        Seed(
            front: "ineffable",
            partOfSpeech: "adjective",
            definition: "too great, beautiful, or extreme to be described in words",
            example: "She described the summit at dawn as ineffable.",
            synonyms: ["indescribable", "unutterable", "inexpressible"],
            dueInDays: 0, easeFactor: 2.5, interval: 0, repetitions: 0,
            createdDaysAgo: 0,
            pastReviews: []
        ),

        // MARK: - Scheduled ahead

        Seed(
            front: "quixotic",
            partOfSpeech: "adjective",
            definition: "hopeful or romantic in a way that is not practical",
            example: "Rewriting the whole codebase in a weekend was a quixotic plan.",
            synonyms: ["idealistic", "impractical", "starry-eyed", "utopian"],
            dueInDays: 2, easeFactor: 2.5, interval: 6, repetitions: 2,
            createdDaysAgo: 16,
            pastReviews: [
                PastReview(daysAgo: 12, hour: 10, quality: 5),
                PastReview(daysAgo: 4, hour: 21, quality: 4)
            ]
        ),
        Seed(
            front: "sycophant",
            partOfSpeech: "noun",
            definition: "a person who praises powerful people in order to get their approval",
            example: "The new director surrounded himself with sycophants.",
            synonyms: ["flatterer", "toady", "bootlicker", "yes-man"],
            dueInDays: 3, easeFactor: 2.6, interval: 6, repetitions: 2,
            createdDaysAgo: 11,
            pastReviews: [
                PastReview(daysAgo: 9, hour: 7, quality: 5),
                PastReview(daysAgo: 3, hour: 23, quality: 5)
            ]
        ),
        Seed(
            front: "pusillanimous",
            partOfSpeech: "adjective",
            definition: "lacking the courage to do difficult or dangerous things",
            example: "Backing out of the demo would look pusillanimous.",
            synonyms: ["timid", "cowardly", "spineless", "fainthearted"],
            dueInDays: 4, easeFactor: 2.18, interval: 6, repetitions: 2,
            createdDaysAgo: 30,
            pastReviews: [
                PastReview(daysAgo: 27, hour: 8, quality: 3),
                PastReview(daysAgo: 20, hour: 22, quality: 2),
                PastReview(daysAgo: 9, hour: 9, quality: 4),
                PastReview(daysAgo: 2, hour: 20, quality: 4)
            ]
        ),
        Seed(
            front: "laconic",
            partOfSpeech: "adjective",
            definition: "using few words in speech or writing",
            example: "His laconic reply to the outage report was a single word: known.",
            synonyms: ["terse", "concise", "curt", "succinct"],
            dueInDays: 9, easeFactor: 2.5, interval: 15, repetitions: 3,
            createdDaysAgo: 20,
            pastReviews: [
                PastReview(daysAgo: 18, hour: 12, quality: 4),
                PastReview(daysAgo: 12, hour: 21, quality: 4),
                PastReview(daysAgo: 6, hour: 18, quality: 4)
            ]
        ),
        Seed(
            front: "anodyne",
            partOfSpeech: "adjective",
            definition: "not likely to offend or upset anyone, often because of being dull",
            example: "The press release was anodyne enough to say nothing at all.",
            synonyms: ["bland", "inoffensive", "innocuous", "tame"],
            dueInDays: 19, easeFactor: 2.5, interval: 37, repetitions: 4,
            createdDaysAgo: 42,
            pastReviews: [
                PastReview(daysAgo: 40, hour: 9, quality: 4),
                PastReview(daysAgo: 39, hour: 20, quality: 4),
                PastReview(daysAgo: 33, hour: 8, quality: 5),
                PastReview(daysAgo: 18, hour: 22, quality: 4)
            ]
        ),
        Seed(
            front: "obstreperous",
            partOfSpeech: "adjective",
            definition: "difficult to control and often noisy",
            example: "An obstreperous crowd drowned out the closing remarks.",
            synonyms: ["boisterous", "unruly", "rowdy", "clamorous"],
            dueInDays: 20, easeFactor: 2.84, interval: 25, repetitions: 5,
            createdDaysAgo: 58,
            pastReviews: [
                PastReview(daysAgo: 56, hour: 7, quality: 5),
                PastReview(daysAgo: 55, hour: 19, quality: 4),
                PastReview(daysAgo: 49, hour: 8, quality: 5),
                PastReview(daysAgo: 34, hour: 21, quality: 5),
                PastReview(daysAgo: 5, hour: 20, quality: 5)
            ]
        ),
        Seed(
            front: "inchoate",
            partOfSpeech: "adjective",
            definition: "only recently begun and therefore not fully formed or developed",
            example: "The proposal was still inchoate, closer to notes than to a plan.",
            synonyms: ["rudimentary", "embryonic", "nascent", "unformed"],
            dueInDays: 28, easeFactor: 2.72, interval: 40, repetitions: 4,
            createdDaysAgo: 36,
            pastReviews: [
                PastReview(daysAgo: 34, hour: 10, quality: 4),
                PastReview(daysAgo: 33, hour: 21, quality: 5),
                PastReview(daysAgo: 27, hour: 9, quality: 5),
                PastReview(daysAgo: 12, hour: 20, quality: 5)
            ]
        )
    ]

    /// Inserts the demo cards only when the store holds no cards at all, so it
    /// never duplicates data or overwrites cards the user made themselves.
    static func seedIfNeeded(modelContext: ModelContext) {
        do {
            var descriptor = FetchDescriptor<Flashcard>()
            descriptor.fetchLimit = 1
            guard try modelContext.fetch(descriptor).isEmpty else { return }

            let calendar = Calendar.current
            let now = Date.now

            for seed in seeds {
                let card = Flashcard(front: seed.front, back: back(for: seed))
                card.createdAt = createdDate(for: seed, now: now, calendar: calendar)
                card.easeFactor = seed.easeFactor
                card.interval = seed.interval
                card.repetitions = seed.repetitions
                card.nextReviewDate = dueDate(daysFromNow: seed.dueInDays, now: now, calendar: calendar)
                modelContext.insert(card)

                for review in seed.pastReviews {
                    let log = ReviewLog(quality: review.quality, card: card)
                    log.date = date(daysAgo: review.daysAgo, hour: review.hour, now: now, calendar: calendar)
                    modelContext.insert(log)
                }
            }

            try modelContext.save()
        } catch {
            assertionFailure("Failed to seed demo data: \(error)")
        }
    }

    private static func back(for seed: Seed) -> String {
        WordDefinition(
            word: seed.front,
            partOfSpeech: seed.partOfSpeech,
            definition: seed.definition,
            example: seed.example,
            synonyms: seed.synonyms
        ).formattedForCardBack
    }

    /// A card is created a few hours before its first review, and a brand new
    /// card is created a few minutes ago so the home screen lists it first.
    private static func createdDate(for seed: Seed, now: Date, calendar: Calendar) -> Date {
        guard let first = seed.pastReviews.first else {
            return calendar.date(byAdding: .minute, value: -20, to: now) ?? now
        }
        let created = date(daysAgo: seed.createdDaysAgo, hour: max(first.hour - 2, 6), now: now, calendar: calendar)
        return min(created, now)
    }

    /// Cards due today are dated at the start of the day (or earlier) so they
    /// pass the repository's `nextReviewDate <= now` check whatever the clock says.
    private static func dueDate(daysFromNow: Int, now: Date, calendar: Calendar) -> Date {
        let startOfDay = calendar.startOfDay(for: now)
        guard let target = calendar.date(byAdding: .day, value: daysFromNow, to: startOfDay) else { return now }
        // Future cards come due in the morning; past ones stay at midnight.
        return daysFromNow <= 0 ? target : calendar.date(bySettingHour: 8, minute: 0, second: 0, of: target) ?? target
    }

    private static func date(daysAgo: Int, hour: Int, now: Date, calendar: Calendar) -> Date {
        guard let day = calendar.date(byAdding: .day, value: -daysAgo, to: now) else { return now }
        return calendar.date(bySettingHour: hour, minute: 15, second: 0, of: day) ?? day
    }
}
