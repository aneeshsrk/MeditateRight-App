//
//  LowWillpowerView.swift
//  MeditateRight
//
//  "I don't feel like meditating today" — short encouragement and option to sit 1 min or read wisdom.
//

import SwiftUI

struct LowWillpowerView: View {
    @ObservedObject var appState: AppState
    let onDismiss: () -> Void
    
    private let message = """
    Often, the resistance to sitting is the very thing that needs to be observed.
    You don't have to do a long session. Try just one minute—or simply read a piece from the Wisdom tab.
    Showing up for one minute still counts. The habit of showing up matters more than the duration.
    """
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text(message)
                        .font(.body)
                    Button("Sit for 1 minute") {
                        appState.presetTimerMinutes = 1
                        appState.selectedTab = 2
                        onDismiss()
                    }
                    .buttonStyle(.borderedProminent)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
            }
            .navigationTitle("Low on willpower?")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", action: onDismiss)
                }
            }
        }
    }
}
