//
//  MeditateRightApp.swift
//  MeditateRight
//
//  Created by Aneesh Ramakrishnan on 2/22/26.
//

import SwiftUI
import CoreData

@main
struct MeditateRightApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
