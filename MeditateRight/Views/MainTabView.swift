//
//  MainTabView.swift
//  MeditateRight
//
//  Bottom navigation bar with 4 tabs: Home, Preparation, Timer, Wisdom.
//

import SwiftUI
import CoreData

struct MainTabView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @ObservedObject var appState: AppState
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \MeditationSession.date, ascending: false)],
        animation: .default
    ) private var sessions: FetchedResults<MeditationSession>
    
    var body: some View {
        TabView(selection: $appState.selectedTab) {
            HomeView(appState: appState, sessions: Array(sessions))
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)
            
            PreparationView()
                .tabItem {
                    Label("Preparation", systemImage: "checklist")
                }
                .tag(1)
            
            TimerView(appState: appState, sessions: Array(sessions))
                .tabItem {
                    Label("Timer", systemImage: "timer")
                }
                .tag(2)
            
            WisdomView()
                .tabItem {
                    Label("Wisdom", systemImage: "book.fill")
                }
                .tag(3)
            
            CommunityView()
                .tabItem {
                    Label("Community", systemImage: "person.2.fill")
                }
                .tag(4)
        }
        .sheet(isPresented: $appState.showReflectionAfterTimer) {
            ReflectionView(
                appState: appState,
                durationSeconds: appState.lastCompletedDurationSeconds,
                onDismiss: { appState.showReflectionAfterTimer = false }
            )
            .environment(\.managedObjectContext, viewContext)
        }
        .sheet(isPresented: $appState.showLowWillpower) {
            LowWillpowerView(appState: appState, onDismiss: { appState.showLowWillpower = false })
        }
        .sheet(isPresented: $appState.showSettings) {
            SettingsView(sessions: Array(sessions), onDismiss: { appState.showSettings = false })
        }
    }
}
