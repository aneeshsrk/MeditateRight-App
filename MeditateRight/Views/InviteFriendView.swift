//
//  InviteFriendView.swift
//  MeditateRight
//
//  Pick a connection and propose a time window to meditate together.
//

import SwiftUI

struct InviteFriendView: View {
    let connections: [Connection]
    let onSent: () -> Void
    let onDismiss: () -> Void
    @State private var selectedConnection: Connection?
    @State private var proposedStart: Date = Date()
    @State private var proposedEnd: Date = Date().addingTimeInterval(20 * 60)
    @State private var useNow = true
    private let calendar = Calendar.current
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Invite a friend") {
                    Picker("Friend", selection: $selectedConnection) {
                        Text("Select…").tag(nil as Connection?)
                        ForEach(connections) { c in
                            Text(c.otherName).tag(c as Connection?)
                        }
                    }
                    .disabled(connections.isEmpty)
                    if connections.isEmpty {
                        Text("Add connections in the Community tab.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Section("Time window") {
                    Toggle("Meditate now (next 20 min)", isOn: $useNow)
                    if !useNow {
                        DatePicker("Start", selection: $proposedStart, displayedComponents: [.date, .hourAndMinute])
                        DatePicker("End", selection: $proposedEnd, displayedComponents: [.date, .hourAndMinute])
                    }
                }
            }
            .navigationTitle("Meditate together")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: onDismiss)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Send invite") {
                        sendInvite()
                    }
                    .disabled(selectedConnection == nil)
                }
            }
        }
        .onChange(of: useNow) { _, useNow in
            if useNow {
                proposedStart = Date()
                proposedEnd = Date().addingTimeInterval(20 * 60)
            }
        }
    }
    
    private func sendInvite() {
        guard let c = selectedConnection else { return }
        let start = useNow ? Date() : proposedStart
        let end = useNow ? Date().addingTimeInterval(20 * 60) : proposedEnd
        ProfileService.sendInvite(toUserId: c.otherUserId, toName: c.otherName, proposedStart: start, proposedEnd: end)
        onSent()
        onDismiss()
    }
}
