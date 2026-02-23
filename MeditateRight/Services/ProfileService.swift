//
//  ProfileService.swift
//  MeditateRight
//
//  Manages my profile, connections, invites, and agreed sessions. Uses UserDefaults; can be backed by CloudKit later.
//

import Foundation

enum ProfileService {
    private static let myUserIdKey = "community_my_user_id"
    private static let myProfileKey = "community_my_profile"
    private static let connectionsKey = "community_connections"
    private static let invitesKey = "community_invites"
    private static let agreedSessionsKey = "community_agreed_sessions"
    private static let appDownloadDateKey = "community_app_download_date"
    
    static var myUserId: String {
        if let existing = UserDefaults.standard.string(forKey: myUserIdKey) {
            return existing
        }
        let new = UUID().uuidString
        UserDefaults.standard.set(new, forKey: myUserIdKey)
        return new
    }
    
    static var appDownloadDate: Date {
        get {
            if let existing = UserDefaults.standard.object(forKey: appDownloadDateKey) as? Date {
                return existing
            }
            let firstLaunch = UserDefaults.standard.object(forKey: "first_launch_date") as? Date ?? Date()
            UserDefaults.standard.set(firstLaunch, forKey: appDownloadDateKey)
            return firstLaunch
        }
        set { UserDefaults.standard.set(newValue, forKey: appDownloadDateKey) }
    }
    
    // MARK: - My profile
    
    static var myProfile: PublicProfile? {
        get {
            guard let data = UserDefaults.standard.data(forKey: myProfileKey),
                  let p = try? JSONDecoder().decode(PublicProfile.self, from: data) else { return nil }
            return p
        }
        set {
            guard let p = newValue else {
                UserDefaults.standard.removeObject(forKey: myProfileKey)
                return
            }
            if let data = try? JSONEncoder().encode(p) {
                UserDefaults.standard.set(data, forKey: myProfileKey)
            }
        }
    }
    
    static func createOrUpdateMyProfile(name: String, currentStreak: Int, plannedTimesToday: [TimeWindow]) {
        let profile = PublicProfile(
            userId: myUserId,
            name: name.isEmpty ? "Meditator" : name,
            appDownloadDate: appDownloadDate,
            currentStreak: currentStreak,
            plannedTimesToday: plannedTimesToday
        )
        myProfile = profile
    }
    
    static func updateMyProfileStreak(_ streak: Int) {
        guard var p = myProfile else { return }
        p.currentStreak = streak
        myProfile = p
    }
    
    static func updateMyPlannedTimesToday(_ windows: [TimeWindow]) {
        guard var p = myProfile else { return }
        p.plannedTimesToday = windows
        myProfile = p
    }
    
    // MARK: - Connections (for now stored locally; in production would sync with backend)
    
    static var connections: [Connection] {
        get {
            (try? UserDefaults.standard.data(forKey: connectionsKey).flatMap {
                try JSONDecoder().decode([Connection].self, from: $0)
            }) ?? []
        }
        set {
            if let data = try? JSONEncoder().encode(newValue) {
                UserDefaults.standard.set(data, forKey: connectionsKey)
            }
        }
    }
    
    static func addConnection(userId: String, name: String) {
        guard !connections.contains(where: { $0.otherUserId == userId }) else { return }
        connections.append(Connection(otherUserId: userId, otherName: name, addedAt: Date()))
    }
    
    // MARK: - Invites
    
    static var invites: [MeditationInvite] {
        get {
            (try? UserDefaults.standard.data(forKey: invitesKey).flatMap {
                try JSONDecoder().decode([MeditationInvite].self, from: $0)
            }) ?? []
        }
        set {
            if let data = try? JSONEncoder().encode(newValue) {
                UserDefaults.standard.set(data, forKey: invitesKey)
            }
        }
    }
    
    static func sendInvite(toUserId: String, toName: String, proposedStart: Date, proposedEnd: Date) {
        let invite = MeditationInvite(
            id: UUID().uuidString,
            fromUserId: myUserId,
            fromName: myProfile?.name ?? "Someone",
            toUserId: toUserId,
            proposedStart: proposedStart,
            proposedEnd: proposedEnd,
            status: .pending,
            agreedStart: nil,
            agreedEnd: nil,
            createdAt: Date()
        )
        invites.append(invite)
    }
    
    static func acceptInvite(_ inviteId: String, agreedStart: Date, agreedEnd: Date) {
        guard let i = invites.firstIndex(where: { $0.id == inviteId }) else { return }
        invites[i].status = .accepted
        invites[i].agreedStart = agreedStart
        invites[i].agreedEnd = agreedEnd
        let session = AgreedSession(
            id: UUID().uuidString,
            user1Id: invites[i].fromUserId,
            user2Id: invites[i].toUserId,
            startTime: agreedStart,
            endTime: agreedEnd,
            createdAt: Date()
        )
        agreedSessions.append(session)
    }
    
    static func declineInvite(_ inviteId: String) {
        if let i = invites.firstIndex(where: { $0.id == inviteId }) {
            invites[i].status = .declined
        }
    }
    
    static var incomingInvites: [MeditationInvite] {
        invites.filter { $0.toUserId == myUserId && $0.status == .pending }
    }
    
    static var outgoingInvites: [MeditationInvite] {
        invites.filter { $0.fromUserId == myUserId && $0.status == .pending }
    }
    
    // MARK: - Agreed sessions
    
    static var agreedSessions: [AgreedSession] {
        get {
            (try? UserDefaults.standard.data(forKey: agreedSessionsKey).flatMap {
                try JSONDecoder().decode([AgreedSession].self, from: $0)
            }) ?? []
        }
        set {
            if let data = try? JSONEncoder().encode(newValue) {
                UserDefaults.standard.set(data, forKey: agreedSessionsKey)
            }
        }
    }
    
    /// Current or upcoming session that includes me. Returns first where endTime > now.
    static func activeOrUpcomingSession(now: Date = Date()) -> AgreedSession? {
        agreedSessions.first { $0.endTime > now && ($0.user1Id == myUserId || $0.user2Id == myUserId) }
    }
    
    /// Whether we're inside the time window (synced session in progress).
    static func isInSyncedWindow(now: Date = Date()) -> Bool {
        guard let s = activeOrUpcomingSession(now: now) else { return false }
        return now >= s.startTime && now < s.endTime
    }
}
