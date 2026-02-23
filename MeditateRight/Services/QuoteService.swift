//
//  QuoteService.swift
//  MeditateRight
//
//  Loads daily quote from local Quotes.plist (or replace with hosted URL later).
//

import Foundation

struct QuoteService {
    private static let quotesKey = "dailyQuotes"
    
    /// Returns a quote for today. Uses day-of-year index into local list; add Quotes.plist with "quotes" array of strings, or uses fallback.
    static func dailyQuote() -> String {
        guard let url = Bundle.main.url(forResource: "Quotes", withExtension: "plist"),
              let data = try? Data(contentsOf: url),
              let plist = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
              let quotes = plist["quotes"] as? [String],
              !quotes.isEmpty else {
            return "The goal is not complete mental clarity—merely the act is beneficial, regardless of how well it's done."
        }
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        let index = (dayOfYear - 1) % quotes.count
        return quotes[index]
    }
}
