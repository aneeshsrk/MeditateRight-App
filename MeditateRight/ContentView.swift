    //
//  ContentView.swift
//  MeditateRight
//
//  Root: Main tab bar (Home, Preparation, Timer, Wisdom) with shared app state.
//

import SwiftUI
import CoreData

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var appState = AppState()
    
    var body: some View {
        MainTabView(appState: appState)
            .environment(\.managedObjectContext, viewContext)
    }
}

#Preview("Full app") {
    ContentView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}

#Preview("Preparation only") {
    PreparationView()
}
