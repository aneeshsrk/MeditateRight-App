//
//  AcceptInviteView.swift
//  MeditateRight
//
//  Accept or decline an invite; when accepting, agree on the time window (use proposed or edit).
//

import SwiftUI

struct AcceptInviteView: View {
    let invite: MeditationInvite
    let onAccept: (Date, Date) -> Void
    let onDecline: () -> Void
    let onDismiss: () -> Void
    @State private var agreedStart: Date
    @State private var agreedEnd: Date
    private let calendar = Calendar.current
    
    init(invite: MeditationInvite, onAccept: @escaping (Date, Date) -> Void, onDecline: @escaping () -> Void, onDismiss: @escaping () -> Void) {
        self.invite = invite
        self.onAccept = onAccept
        self.onDecline = onDecline
        self.onDismiss = onDismiss
        _agreedStart = State(initialValue: invite.proposedStart)
        _agreedEnd = State(initialValue: invite.proposedEnd)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text("\(invite.fromName) invited you to meditate together.")
                }
                Section("Proposed time") {
                    Text("\(invite.proposedStart.formatted(date: .abbreviated, time: .shortened)) – \(invite.proposedEnd.formatted(date: .abbreviated, time: .shortened))")
                }
                Section("Agreed time (edit if you like)") {
                    DatePicker("Start", selection: $agreedStart, displayedComponents: [.date, .hourAndMinute])
                    DatePicker("End", selection: $agreedEnd, displayedComponents: [.date, .hourAndMinute])
                }
            }
            .navigationTitle("Invitation")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Decline") {
                        onDecline()
                        onDismiss()
                    }
                    .foregroundStyle(.red)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Accept") {
                        let end = agreedEnd > agreedStart ? agreedEnd : agreedStart.addingTimeInterval(20 * 60)
                        onAccept(agreedStart, end)
                        onDismiss()
                    }
                }
            }
        }
    }
}
