//
//  HomeView.swift
//  MeditateRight
//
//  Daily Quote, Quick Start, streak (with "Why no total minute timer" dropdown), "I don't feel like meditating" button.
//

import SwiftUI
import CoreData

struct HomeView: View {
    @ObservedObject var appState: AppState
    let sessions: [MeditationSession]
    @State private var quote: String = ""
    @State private var streakExpanded = false
    @State private var showPlannedTimeEditor = false
    @State private var showInviteFriend = false
    
    private var streak: Int {
        StreakAndTotalService.consecutiveDaysStreak(sessions: sessions)
    }
    
    private var plannedTimes: [TimeWindow] {
        ProfileService.myProfile?.plannedTimesToday ?? []
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    dailyQuoteSection
                    streakSection
                    plannedMeditationSection
                    quickStartSection
                    meditateWithFriendButton
                    lowWillpowerButton
                }
                .padding()
            }
            .navigationTitle("Home")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        appState.showSettings = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                    }
                }
            }
            .onAppear { quote = QuoteService.dailyQuote(); refreshProfileStreak() }
            .sheet(isPresented: $showPlannedTimeEditor) {
                PlannedTimeEditorView(
                    onSave: { start, end in
                        var list = plannedTimes
                        list.append(TimeWindow(start: start, end: end))
                        savePlannedTimes(list)
                    },
                    onDismiss: { showPlannedTimeEditor = false }
                )
            }
            .sheet(isPresented: $showInviteFriend) {
                InviteFriendView(
                    connections: ProfileService.connections,
                    onSent: { },
                    onDismiss: { showInviteFriend = false }
                )
            }
        }
    }
    
    private func refreshProfileStreak() {
        ProfileService.updateMyProfileStreak(streak)
    }
    
    private func savePlannedTimes(_ windows: [TimeWindow]) {
        ProfileService.updateMyPlannedTimesToday(windows)
    }
    
    private func removePlannedTime(at offsets: IndexSet) {
        var list = plannedTimes
        list.remove(atOffsets: offsets)
        savePlannedTimes(list)
    }
    
    private var plannedMeditationSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Planned meditation today")
                    .font(.headline)
                Spacer()
                Button("Add time") {
                    showPlannedTimeEditor = true
                }
            }
            if plannedTimes.isEmpty {
                Text("No planned times. Add a window so friends can see when you might meditate.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(Array(plannedTimes.enumerated()), id: \.offset) { index, w in
                    HStack {
                        Text(formatTimeWindow(w))
                            .font(.subheadline)
                        Spacer()
                        Button(role: .destructive) {
                            removePlannedTime(at: IndexSet(integer: index))
                        } label: {
                            Image(systemName: "trash")
                        }
                    }
                }
            }
        }
    }
    
    private func formatTimeWindow(_ w: TimeWindow) -> String {
        let f = DateFormatter()
        f.timeStyle = .short
        return "\(f.string(from: w.start)) – \(f.string(from: w.end))"
    }
    
    private var meditateWithFriendButton: some View {
        Button {
            showInviteFriend = true
        } label: {
            Label("Meditate with a friend", systemImage: "person.2.fill")
                .frame(maxWidth: .infinity)
                .padding()
        }
        .buttonStyle(.bordered)
    }
    
    private var dailyQuoteSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Daily Quote")
                .font(.headline)
            Text(quote)
                .font(.body)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    private var streakSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("\(streak)")
                    .font(.largeTitle.bold())
                Text("day streak")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }
            Button {
                withAnimation { streakExpanded.toggle() }
            } label: {
                HStack {
                    Text("Why no total minute timer")
                        .font(.subheadline)
                    Image(systemName: streakExpanded ? "chevron.up" : "chevron.down")
                        .font(.caption)
                }
                .foregroundStyle(.secondary)
            }
            if streakExpanded {
                Text("This rewards the habit of showing up rather than the quantity of time spent. If you miss a day, the streak resets to zero, emphasizing the importance of daily discipline. There are no streak savers. A missed day is a reset.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)
            }
        }
    }
    
    private var quickStartSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Quick Start")
                .font(.headline)
            Button {
                appState.selectedTab = 2
            } label: {
                Label("Start meditation", systemImage: "play.circle.fill")
                    .frame(maxWidth: .infinity)
                    .padding()
            }
            .buttonStyle(.borderedProminent)
        }
    }
    
    private var lowWillpowerButton: some View {
        Button {
            appState.showLowWillpower = true
        } label: {
            Text("I don't feel like meditating today.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
}
