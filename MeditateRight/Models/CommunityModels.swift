//
//  CommunityModels.swift
//  MeditateRight
//
//  Profile, connections, invites, and synced sessions for community features.
//

import Foundation

struct TimeWindow: Codable, Hashable {
    var start: Date  // today, time only matters
    var end: Date
}

struct PublicProfile: Identifiable, Codable, Equatable {
    var id: String { userId }
    var userId: String
    var name: String
    var appDownloadDate: Date
    var currentStreak: Int
    var plannedTimesToday: [TimeWindow]
}

struct Connection: Identifiable, Codable, Equatable, Hashable {
    var id: String { otherUserId }
    var otherUserId: String
    var otherName: String
    var addedAt: Date
}

struct MeditationInvite: Identifiable, Codable, Equatable {
    var id: String
    var fromUserId: String
    var fromName: String
    var toUserId: String
    var proposedStart: Date
    var proposedEnd: Date
    var status: InviteStatus
    var agreedStart: Date?
    var agreedEnd: Date?
    var createdAt: Date
    
    enum InviteStatus: String, Codable {
        case pending
        case accepted
        case declined
    }
}

struct AgreedSession: Identifiable, Codable, Equatable {
    var id: String
    var user1Id: String
    var user2Id: String
    var startTime: Date
    var endTime: Date
    var createdAt: Date
}
