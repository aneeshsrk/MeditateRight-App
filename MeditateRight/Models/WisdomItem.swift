//
//  WisdomItem.swift
//  MeditateRight
//
//  A wisdom entry with optional tags for adaptive selection.
//

import Foundation

struct WisdomItem: Identifiable {
    let id: String
    let text: String
    let tags: [String]
    
    static func from(plistItem: Any) -> WisdomItem? {
        if let s = plistItem as? String {
            return WisdomItem(id: UUID().uuidString, text: s, tags: ["general"])
        }
        if let dict = plistItem as? [String: Any],
           let text = dict["text"] as? String {
            let tags = (dict["tags"] as? [String]) ?? ["general"]
            return WisdomItem(id: (dict["id"] as? String) ?? UUID().uuidString, text: text, tags: tags)
        }
        return nil
    }
}
