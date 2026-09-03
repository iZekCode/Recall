//
//  SM2EngineTests.swift
//  RecallTests
//
//  Created by Filbert Naldo Wijaya on 03/09/26.
//

import Testing
@testable import Recall

struct SM2EngineTests {
    // A new card answered correctly should move to a 1-day interval and increment repetitions to 1
    @Test func testScenario1() {
        let result = SM2Engine.schedule(
            quality: 4,
            easeFactor: 2.5,
            interval: 0,
            repetitions: 0
        )
        #expect(result.interval == 1)
        #expect(result.repetitions == 1)
    }
    
    // The second consecutive correct answer should set the interval to 6 days
    @Test func testScenario2() {
        let result = SM2Engine.schedule(
            quality: 4,
            easeFactor: 2.5,
            interval: 1,
            repetitions: 1
        )
        #expect(result.interval == 6)
        #expect(result.repetitions == 2)
    }
    
    // From the third repetition onward, the new interval is the previous interval multiplied by the ease factor
    @Test func testScenario3() {
        let result = SM2Engine.schedule(
            quality: 5,
            easeFactor: 2.5,
            interval: 6,
            repetitions: 2
        )
        #expect(result.interval == 15)
        #expect(result.repetitions == 3)
    }
    
    // An incorrect answer (quality < 3) should reset repetitions to 0 and interval to 1 day, regardless of history
    @Test func testScenario4() {
        let result = SM2Engine.schedule(
            quality: 1,
            easeFactor: 2.5,
            interval: 15,
            repetitions: 3
        )
        #expect(result.interval == 1)
        #expect(result.repetitions == 0)
    }
    
    // The ease factor must never drop below 1.3, even after repeated poor-quality answers
    @Test func testScenario5() {
        let result = SM2Engine.schedule(
            quality: 0,
            easeFactor: 1.3,
            interval: 1,
            repetitions: 0
        )
        #expect(result.easeFactor == 1.3)
    }
    
    // A perfect answer (quality 5) should increase the ease factor, making future intervals grow faster for well-known cards
    @Test func testScenario6() {
        let result = SM2Engine.schedule(
            quality: 5,
            easeFactor: 2.5,
            interval: 6,
            repetitions: 2
        )
        #expect(result.easeFactor > 2.5)
    }
}
