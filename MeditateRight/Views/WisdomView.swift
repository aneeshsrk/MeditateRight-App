//
//  WisdomView.swift
//  MeditateRight
//
//  "Why Meditate?" first box (formatted); sections 2–4 as separate boxes; then numbered wisdom items.
//

import SwiftUI

struct WisdomView: View {
    private let items = WisdomService.loadItems()
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    whyMeditateFirstBox
                    numberedWisdomBox(number: 2, text: WhyMeditateContent.box2)
                    numberedWisdomBox(number: 3, text: WhyMeditateContent.box3)
                    numberedWisdomBox(number: 4, text: WhyMeditateContent.box4)
                    ForEach(Array(items.enumerated()), id: \.offset) { index, text in
                        numberedWisdomBox(number: index + 5, text: text)
                    }
                }
                .padding()
            }
            .navigationTitle("Wisdom")
        }
    }
    
    private var whyMeditateFirstBox: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Why Meditate?")
                .font(.title2.bold())
            Text("1) What does meditation give you:")
                .font(.headline)
            Text("Neurobiological and Physiological Evidence")
                .font(.subheadline.bold())
            Text(WhyMeditateContent.introParagraph)
                .font(.body)
            VStack(alignment: .leading, spacing: 8) {
                ForEach(Array(WhyMeditateContent.neurobiologicalItems.enumerated()), id: \.offset) { _, item in
                    labeledListItem(label: item.label, body: item.body)
                }
            }
            Text("Scriptural Foundations and Spiritual Significance (Ignore)")
                .font(.subheadline.bold())
            Text(WhyMeditateContent.scripturalHeader)
                .font(.body)
            VStack(alignment: .leading, spacing: 8) {
                ForEach(Array(WhyMeditateContent.scripturalItems.enumerated()), id: \.offset) { _, item in
                    labeledListItem(label: item.label, body: item.body)
                }
            }
            Text(WhyMeditateContent.whyYouShouldntCareTitle)
                .font(.subheadline.bold())
            Text(WhyMeditateContent.whyYouShouldntCareBody)
                .font(.body)
                .padding(.leading, 16)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    private func labeledListItem(label: String, body: String) -> some View {
        HStack(alignment: .top, spacing: 6) {
            Text("• ")
                .font(.body)
            (Text(label + ": ").bold() + Text(body))
                .font(.body)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private func numberedWisdomBox(number: Int, text: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("\(number)")
                .font(.title3.bold())
                .foregroundStyle(.secondary)
            Text(text)
                .font(.body)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.tertiarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
