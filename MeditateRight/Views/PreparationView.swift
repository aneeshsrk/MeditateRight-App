//
//  PreparationView.swift
//  MeditateRight
//
//  Pre-meditation guidelines: expandable sections (tap to show full text).
//

import SwiftUI

struct PreparationView: View {
    @State private var expandedIds: Set<String> = []
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(PreparationContent.sections) { section in
                    DisclosureGroup(
                        isExpanded: Binding(
                            get: { expandedIds.contains(section.id) },
                            set: { if $0 { expandedIds.insert(section.id) } else { expandedIds.remove(section.id) } }
                        )
                    ) {
                        Text(section.body)
                            .font(.body)
                            .padding(.vertical, 4)
                    } label: {
                        Text(section.title)
                            .font(.headline)
                    }
                }
            }
            .navigationTitle("Preparation")
        }
    }
}
