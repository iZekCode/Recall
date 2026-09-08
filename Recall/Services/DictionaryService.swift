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
    let synonyms: [String]?
}

extension WordDefinition {
    var formattedForCardBack: String {
        var text = "(\(partOfSpeech)) \(definition)"
        if let example {
            text += "\n\nExample:\n\(example)"
        }
        if let synonyms, !synonyms.isEmpty {
            text += "\n\nSynonyms:\n\(synonyms.joined(separator: ", "))"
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

struct MeriamWebsterAPIKeys {
    let learnersDictionaryKey: String
    let collegiateThesaurusKey: String
}

final class DictionaryService: DictionaryServiceProtocol {
    private let session: URLSession
    private let apiKeys: MeriamWebsterAPIKeys
    private let learnersDictionaryBaseURL = "https://www.dictionaryapi.com/api/v3/references/learners/json/"
    private let collegiateThesaurusBaseURL = "https://www.dictionaryapi.com/api/v3/references/thesaurus/json/"
    
    init(apiKeys: MeriamWebsterAPIKeys, session: URLSession = .shared) {
        self.apiKeys = apiKeys
        self.session = session
    }
    
    func fetchDefinition(for word: String) async throws -> WordDefinition {
        let (partOfSpeech, definition, example) = try await fetchLearnersDefinition(for: word)
        let synonyms = try? await fetchThesaurusSynonyms(for: word)
        
        return WordDefinition (
            word: word,
            partOfSpeech: partOfSpeech,
            definition: definition,
            example: example,
            synonyms: synonyms
        )
    }
    
    private func fetchLearnersDefinition(for word: String) async throws -> (partOfSpeech: String, definition: String, example: String?) {
        let data = try await fetchRawResponse(word: word, baseURL: learnersDictionaryBaseURL, apiKey: apiKeys.learnersDictionaryKey)
        
        // decode as LearnersDictionaryEntry
        // if failed, decode as [String] -> MW's return format if word not found -> array of spelling suggestions
        // if also failed, response not recognized
        guard let entries = try? JSONDecoder().decode([LearnersDictionaryEntry].self, from: data) else {
            if(try? JSONDecoder().decode([String].self, from: data)) != nil {
                throw DictionaryServiceError.wordNotFound
            }
            throw DictionaryServiceError.decodingFailed
        }
        
        guard let entry = bestMatchingEntry(from: entries, word: word, stems: { $0.meta.stems }),
              let shortdef = entry.shortdef?.first else {
            throw DictionaryServiceError.wordNotFound
        }
        
        let example = entry.def?.compactMap { firstExampleSentence(in: $0) }.first
        
        return (entry.fl ?? "unknown", shortdef, example)
    }
    
    private func fetchThesaurusSynonyms(for word: String) async throws -> [String]? {
        let data = try await fetchRawResponse(word: word, baseURL: collegiateThesaurusBaseURL, apiKey: apiKeys.collegiateThesaurusKey)
        
        guard let entries = try? JSONDecoder().decode([ThesaurusEntry].self, from: data),
              let entry = bestMatchingEntry(from: entries, word: word, stems: { $0.meta.stems }),
              let synonyms = entry.meta.syns?.first,
              !synonyms.isEmpty else {
            return nil
        }
        
        return Array(synonyms.prefix(5))
    }
    
    private func fetchRawResponse(word: String, baseURL: String, apiKey: String) async throws -> Data {
        guard let encodedWord = word.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed),
              let url = URL(string: "\(baseURL)\(encodedWord)?key=\(apiKey)") else {
            throw DictionaryServiceError.invalidResponse
        }
        
        let (data, response) = try await session.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw DictionaryServiceError.invalidResponse
        }
        
        return data
    }
    
    private func bestMatchingEntry<T>(from entries: [T], word: String, stems: (T) -> [String]?) -> T? {
        let lowercasedWord = word.lowercased()
        if let exact = entries.first(where: { stems($0)?.contains(where: { $0.lowercased() == lowercasedWord }) == true }) {
            return exact
        }
        return entries.first
    }
    
    // recursive function looking for 2-elements array in form of ["vis", [...]], where [...] contains objects that have "t" keys
    private func firstExampleSentence(in value: JSONValue) -> String? {
        if case .array(let items) = value {
            if items.count == 2, case .string("vis") = items[0], case .array(let illustrations) = items[1] {
                for illustration in illustrations {
                    if case .object(let fields) = illustration, case .string(let text)? = fields["t"] {
                        return cleanMarkup(text)
                    }
                }
            }
            for item in items {
                if let found = firstExampleSentence(in: item) {
                    return found
                }
            }
        }
        if case .object(let fields) = value {
            for (_, child) in fields {
                if let found = firstExampleSentence(in: child) {
                    return found
                }
            }
        }
        return nil
    }
    
    private func cleanMarkup(_ text: String) -> String {
        var result = text
        result = result.replacingOccurrences(of: #"\{/\w+\}"#, with: "", options: .regularExpression)
        result = result.replacingOccurrences(of: #"\{\w+\|([^{}|]*)(\|[^{}]*)*\}"#, with: "$1", options: .regularExpression)
        result = result.replacingOccurrences(of: #"\{\w+\}"#, with: "", options: .regularExpression)
        return result.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

// Raw JSON shape API

private struct LearnersDictionaryEntry: Decodable {
    let meta: Meta
    let fl: String?
    let shortdef: [String]?
    let def: [JSONValue]?
    
    struct Meta: Decodable {
        let id: String
        let stems: [String]?
    }
}

private struct ThesaurusEntry: Decodable {
    let meta: Meta
    let fl: String?
    let shortdef: [String]?
    
    struct Meta: Decodable {
        let id: String
        let stems: [String]?
        let syns: [[String]]?
        let ants: [[String]]?
    }
}

private enum JSONValue: Decodable {
    case string(String)
    case number(Double)
    case bool(Bool)
    case null
    case array([JSONValue])
    case object([String: JSONValue])

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil() {
            self = .null
        } else if let value = try? container.decode(Bool.self) {
            self = .bool(value)
        } else if let value = try? container.decode(Double.self) {
            self = .number(value)
        } else if let value = try? container.decode(String.self) {
            self = .string(value)
        } else if let value = try? container.decode([JSONValue].self) {
            self = .array(value)
        } else if let value = try? container.decode([String: JSONValue].self) {
            self = .object(value)
        } else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Unsupported JSON value")
        }
    }
}
