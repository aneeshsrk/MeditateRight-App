//
//  AppState.swift
//  MeditateRight
//
//  Global navigation and timer → reflection flow.
//

import SwiftUI
import Combine

@MainActor
final class AppState: ObservableObject {
    /// When true, show Reflection sheet after timer ends.
    @Published var showReflectionAfterTimer = false
    /// Duration just completed (for reflection).
    @Published var lastCompletedDurationSeconds: Int = 0
    /// Present "I don't feel like meditating" flow.
    @Published var showLowWillpower = false
    /// Present Settings.
    @Published var showSettings = false
    /// Selected tab (0 Home, 1 Preparation, 2 Timer, 3 Wisdom, 4 Community).
    @Published var selectedTab: Int = 0
    /// When set, TimerView presets duration and switches to Timer tab; then clears.
    @Published var presetTimerMinutes: Int?
}
