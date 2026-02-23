//
//  CommunityView.swift
//  MeditateRight
//
//  Browse profiles (yours + connections), pending invites, add connection.
//

import SwiftUI
import CoreData

struct CommunityView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \MeditationSession.date, ascending: false)],
        animation: .default
    ) private var sessions: FetchedResults<MeditationSession>
    
    @State private var myProfile: PublicProfile? = ProfileService.myProfile
    @State private var connections: [Connection] = ProfileService.connections
    @State private var incomingInvites: [MeditationInvite] = ProfileService.incomingInvites
    @State private var showAddConnection = false
    @State private var selectedProfile: PublicProfile?
    @State private var selectedInvite: MeditationInvite?
    
    private var streak: Int {
        StreakAndTotalService.consecutiveDaysStreak(sessions: Array(sessions))
    }
    
    var body: some View {
        NavigationStack {
            List {
                Section("Pending invites") {
                    if incomingInvites.isEmpty {
                        Text("No pending invites")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(incomingInvites) { invite in
                            Button {
                                selectedInvite = invite
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(invite.fromName)
                                            .font(.headline)
                                        Text("\(invite.proposedStart.formatted(date: .omitted, time: .shortened)) – \(invite.proposedEnd.formatted(date: .omitted, time: .shortened))")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                }
                            }
                        }
                    }
                }
                Section("Profiles") {
                    if let me = myProfile {
                        Button {
                            selectedProfile = me
                        } label: {
                            HStack {
                                Text(me.name)
                                    .font(.headline)
                                Text("(you)")
                                    .foregroundStyle(.secondary)
                                Spacer()
                                Text("\(me.currentStreak) day streak")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    } else {
                        Text("Create your profile in Settings to appear here.")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(connections) { c in
                        Button {
                            selectedProfile = profileForConnection(c)
                        } label: {
                            HStack {
                                Text(c.otherName)
                                    .font(.headline)
                                Spacer()
                            }
                        }
                    }
                }
            }
            .navigationTitle("Community")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddConnection = true
                    } label: {
                        Image(systemName: "person.badge.plus")
                    }
                }
            }
            .onAppear {
                refresh()
            }
            .sheet(isPresented: $showAddConnection) {
                AddConnectionView(onAdded: { refresh() }, onDismiss: { showAddConnection = false })
            }
            .sheet(item: $selectedProfile) { profile in
                NavigationStack {
                    ProfileDetailView(profile: profile, onDismiss: { selectedProfile = nil })
                }
            }
            .sheet(item: $selectedInvite) { invite in
                AcceptInviteView(
                    invite: invite,
                    onAccept: { start, end in
                        ProfileService.acceptInvite(invite.id, agreedStart: start, agreedEnd: end)
                        refresh()
                        selectedInvite = nil
                    },
                    onDecline: {
                        ProfileService.declineInvite(invite.id)
                        refresh()
                    },
                    onDismiss: { selectedInvite = nil }
                )
            }
        }
    }
    
    private func refresh() {
        ProfileService.updateMyProfileStreak(streak)
        myProfile = ProfileService.myProfile
        connections = ProfileService.connections
        incomingInvites = ProfileService.incomingInvites
    }
    
    private func profileForConnection(_ c: Connection) -> PublicProfile? {
        if c.otherUserId == ProfileService.myUserId { return myProfile }
        return PublicProfile(
            userId: c.otherUserId,
            name: c.otherName,
            appDownloadDate: Date(),
            currentStreak: 0,
            plannedTimesToday: []
        )
    }
}

