//
//  DictionaryService.swift
//  Recall
//
//  Created by Filbert Naldo Wijaya on 04/09/26.
//

import Foundation

struct WordDefinition {
    let word: String
    let partOfSpeech: String
    let definition: String
    let example: String?
}

extension WordDefinition {
    var formattedForCardBack: String {
        var text = "(\(partOfSpeech)) \(definition)"
        if let example {
            text += "\n\nExample: \(example)"
        }
        return text
    }
}

enum DictionaryServiceError: Error {
    case wordNotFound
    case invalidResponse
    case decodingFailed
}

protocol DictionaryServiceProtocol {
    func fetchDefinition(for word: String) async throws -> WordDefinition
}

final class DictionaryService: DictionaryServiceProtocol {
    private let session: URLSession
    private let baseURL = "https://api.dictionaryapi.dev/api/v2/entries/en/"
    
    init(session: URLSession = .shared) {
        self.session = session
    }
    
    func fetchDefinition(for word: String) async throws -> WordDefinition {
        guard let encodedWord = word.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed),
              let url = URL(string: baseURL + encodedWord) else {
            throw DictionaryServiceError.invalidResponse
        }

        let (data, response) = try await session.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw DictionaryServiceError.invalidResponse
        }
        guard httpResponse.statusCode == 200 else {
            throw DictionaryServiceError.wordNotFound
        }
        
        do {
            let entries = try JSONDecoder().decode([DictionaryAPIEntry].self, from: data)
            guard let firstEntry = entries.first,
                  let firstMeaning = firstEntry.meanings.first,
                  let firstDefinition = firstMeaning.definitions.first else {
                throw DictionaryServiceError.decodingFailed
            }
            return WordDefinition(
                word: firstEntry.word,
                partOfSpeech: firstMeaning.partOfSpeech,
                definition: firstDefinition.definition,
                example: firstDefinition.example
            )
        } catch {
            throw DictionaryServiceError.decodingFailed
        }
    }
}

// Raw JSON shape API

private struct DictionaryAPIEntry: Decodable {
    let word: String
    let meanings: [DictionaryAPIMeaning]
}

private struct DictionaryAPIMeaning: Decodable {
    let partOfSpeech: String
    let definitions: [DictionaryAPIDefinition]
}

private struct DictionaryAPIDefinition: Decodable {
    let definition: String
    let example: String?
}
