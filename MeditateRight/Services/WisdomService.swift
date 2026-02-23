//
//  WisdomService.swift
//  MeditateRight
//
//  Loads wisdom from Wisdom.plist. Supports "items" as [String] or [Dict with "text" and "tags"].
//

import Foundation

struct WisdomService {
    /// For Wisdom tab: plain list of strings.
    static func loadItems() -> [String] {
        loadTaggedItems().map(\.text)
    }
    
    /// For adaptive selection: items with tags. Parses both string and dict entries.
    static func loadTaggedItems() -> [WisdomItem] {
        guard let url = Bundle.main.url(forResource: "Wisdom", withExtension: "plist"),
              let data = try? Data(contentsOf: url),
              let plist = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
              let raw = plist["items"] as? [Any], !raw.isEmpty else {
            return defaultTaggedWisdom
        }
        let parsed = raw.compactMap { WisdomItem.from(plistItem: $0) }
        return parsed.isEmpty ? defaultTaggedWisdom : parsed
    }
    
    private static let defaultTaggedWisdom: [WisdomItem] = [
        WisdomItem(id: "1", text: "There is no such thing as a bad meditation. A \"bad\" meditation is only the one you didn't do.", tags: ["general", "distraction"]),
        WisdomItem(id: "2", text: "The struggle is meditation. If you spent 20 minutes being distracted and realized it 20 times, you performed 20 reps of mindfulness.", tags: ["distraction", "stick"]),
        WisdomItem(id: "3", text: "Pain is inevitable. But the more you watch the pain's birth and death, the more you internalize its transitory nature.", tags: ["pain", "physical"]),
        WisdomItem(id: "4", text: "Often, the resistance to sitting is the very thing that needs to be observed.", tags: ["general", "stick"]),
        WisdomItem(id: "5", text: "Approach every meditation as though it's your first. Time meditated should not be the focus.", tags: ["general"]),
        WisdomItem(id: "6", text: "These are pointers, not laws. If a chair or lying down is what achieves stillness today, adapt without guilt.", tags: ["physical", "general"])
    ]
}
