//
//  AdaptiveWisdomService.swift
//  MeditateRight
//
//  Selects one piece of wisdom from the repository based on post-meditation survey.
//  Uses rule-based selection by default; optional OpenAI API for AI-powered selection.
//

import Foundation

struct SurveyResponse {
    var distractingThoughts: Bool
    var restlessness: Bool
    var physicality: Bool
    var difficultyToDo: Double
    var difficultyStick: Double
    var painLevel: Double
    var freeText: String
}

enum AdaptiveWisdomService {
    private static let apiKeyKey = "openai_api_key"
    
    /// Returns the API key if set in UserDefaults (e.g. from Settings). Prefer Keychain in production.
    static var openAIAPIKey: String? {
        get { UserDefaults.standard.string(forKey: apiKeyKey) }
        set { UserDefaults.standard.set(newValue, forKey: apiKeyKey) }
    }
    
    /// Selects one wisdom string. Uses AI (with ranking) when API key is set; else rule-based. Free text is used by AI to rank relevance.
    static func selectWisdom(for response: SurveyResponse) async -> String {
        let items = WisdomService.loadTaggedItems()
        guard !items.isEmpty else { return "The act of sitting is enough." }
        
        if let key = openAIAPIKey, !key.isEmpty {
            if let ai = await selectViaOpenAI(survey: response, items: items, apiKey: key) {
                return ai
            }
        }
        return ruleBasedSelection(survey: response, items: items)
    }
    
    // MARK: - Rule-based (priority: pain > stick > distraction > restlessness > physical > general)
    
    private static func ruleBasedSelection(survey: SurveyResponse, items: [WisdomItem]) -> String {
        let tag: String
        if survey.painLevel >= 7 {
            tag = "pain"
        } else if survey.difficultyStick >= 7 {
            tag = "stick"
        } else if survey.distractingThoughts {
            tag = "distraction"
        } else if survey.restlessness {
            tag = "restlessness"
        } else if survey.physicality {
            tag = "physical"
        } else {
            tag = "general"
        }
        let matches = items.filter { $0.tags.contains(tag) }
        let pool = matches.isEmpty ? items : matches
        return pool.randomElement()?.text ?? items.first!.text
    }
    
    // MARK: - OpenAI (optional)
    
    private static func selectViaOpenAI(survey: SurveyResponse, items: [WisdomItem], apiKey: String) async -> String? {
        let summary = surveySummary(survey)
        let wisdomList = items.map(\.text).joined(separator: "\n• ")
        var prompt = """
        The user just completed a meditation. Survey: \(summary)
        """
        if !survey.freeText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            prompt += """
            
            They also wrote: "\(survey.freeText)"
            """
        }
        prompt += """
        
        
        Rank every wisdom quote below by relevance to this person's state (1 = most relevant). Then reply with ONLY the exact text of the single most relevant quote—nothing else, no quotes around it, no numbering, no explanation.
        
        • \(wisdomList)
        """
        
        guard let url = URL(string: "https://api.openai.com/v1/chat/completions") else { return nil }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let body: [String: Any] = [
            "model": "gpt-4o-mini",
            "messages": [
                ["role": "user", "content": prompt]
            ],
            "max_tokens": 200,
            "temperature": 0.3
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let choices = json["choices"] as? [[String: Any]],
                  let first = choices.first,
                  let message = first["message"] as? [String: Any],
                  var content = message["content"] as? String else { return nil }
            content = content.trimmingCharacters(in: .whitespacesAndNewlines)
            if content.hasPrefix("\"") { content = String(content.dropFirst().dropLast()) }
            return content.isEmpty ? nil : content
        } catch {
            return nil
        }
    }
    
    private static func surveySummary(_ s: SurveyResponse) -> String {
        var parts: [String] = []
        if s.distractingThoughts { parts.append("lots of distracting thoughts") }
        if s.restlessness { parts.append("restlessness / couldn't sit still") }
        if s.physicality { parts.append("physical discomfort (itching, cramps, etc.)") }
        parts.append("difficulty to do: \(Int(s.difficultyToDo))/10")
        parts.append("difficulty to stick full time: \(Int(s.difficultyStick))/10")
        parts.append("pain level: \(Int(s.painLevel))/10")
        return parts.joined(separator: "; ")
    }
}
