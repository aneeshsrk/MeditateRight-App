//
//  StreakAndTotalService.swift
//  MeditateRight
//
//  Consecutive-day streak (from sessions) and total time for settings. No gamification of total minutes.
//

import Foundation
import CoreData

struct StreakAndTotalService {
    /// Consecutive days with at least one meditation session. Resets when a day is missed; no streak savers.
    static func consecutiveDaysStreak(sessions: [MeditationSession]) -> Int {
        let calendar = Calendar.current
        let sortedDates = sessions
            .compactMap { $0.date }
            .map { calendar.startOfDay(for: $0) }
            .reduce(into: Set<Date>()) { $0.insert($1) }
            .sorted(by: >)
        guard let mostRecent = sortedDates.first else { return 0 }
        let today = calendar.startOfDay(for: Date())
        if mostRecent < today {
            return 0
        }
        var streak = 0
        var expected = today
        for d in sortedDates {
            if d == expected {
                streak += 1
                expected = calendar.date(byAdding: .day, value: -1, to: expected) ?? expected
            } else if d < expected {
                break
            }
        }
        return streak
    }
    
    /// Total seconds meditated (for settings only).
    static func totalMeditationSeconds(sessions: [MeditationSession]) -> Int {
        sessions.reduce(0) { $0 + Int($1.durationSeconds) }
    }
}
