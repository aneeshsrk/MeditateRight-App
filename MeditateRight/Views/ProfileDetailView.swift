//
//  ProfileDetailView.swift
//  MeditateRight
//
//  Public profile: name, app download date, streak, planned meditation time(s).
//

import SwiftUI

struct ProfileDetailView: View {
    let profile: PublicProfile
    var onDismiss: (() -> Void)?
    
    private static var timeFormatter: DateFormatter {
        let f = DateFormatter()
        f.timeStyle = .short
        return f
    }
    
    var body: some View {
        List {
            Section {
                LabeledContent("Name", value: profile.name)
                LabeledContent("App download date", value: profile.appDownloadDate.formatted(date: .abbreviated, time: .omitted))
                LabeledContent("Active streak", value: "\(profile.currentStreak) days")
            }
            Section("Planned meditation today") {
                if profile.plannedTimesToday.isEmpty {
                    Text("No planned times")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(Array(profile.plannedTimesToday.enumerated()), id: \.offset) { _, w in
                        Text("\(Self.timeFormatter.string(from: w.start)) – \(Self.timeFormatter.string(from: w.end))")
                    }
                }
            }
        }
        .navigationTitle("Profile")
        .toolbar {
            if onDismiss != nil {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", action: { onDismiss?() })
                }
            }
        }
    }
}
