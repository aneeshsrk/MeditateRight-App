//
//  PlannedTimeEditorView.swift
//  MeditateRight
//
//  Add or edit a planned meditation time window for today.
//

import SwiftUI

struct PlannedTimeEditorView: View {
    let onSave: (Date, Date) -> Void
    let onDismiss: () -> Void
    @State private var startTime: Date = Date()
    @State private var endTime: Date = Date().addingTimeInterval(20 * 60)
    
    private var calendar: Calendar { Calendar.current }
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    DatePicker("Start", selection: $startTime, displayedComponents: .hourAndMinute)
                    DatePicker("End", selection: $endTime, displayedComponents: .hourAndMinute)
                } header: {
                    Text("Today's window")
                } footer: {
                    Text("Your planned time is visible on your profile. You can invite a friend to meditate in this window.")
                }
            }
            .navigationTitle("Planned time")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: onDismiss)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let today = calendar.startOfDay(for: Date())
                        let start = calendar.date(byAdding: .hour, value: calendar.component(.hour, from: startTime), to: today)
                            .flatMap { calendar.date(byAdding: .minute, value: calendar.component(.minute, from: startTime), to: $0) } ?? startTime
                        var end = calendar.date(byAdding: .hour, value: calendar.component(.hour, from: endTime), to: today)
                            .flatMap { calendar.date(byAdding: .minute, value: calendar.component(.minute, from: endTime), to: $0) } ?? endTime
                        if end <= start { end = start.addingTimeInterval(20 * 60) }
                        onSave(start, end)
                        onDismiss()
                    }
                }
            }
        }
    }
}
