//
//  Persistence.swift
//  MeditateRight
//
//  Created by Aneesh Ramakrishnan on 2/22/26.
//

import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    @MainActor
    static let preview: PersistenceController = {
        var result: PersistenceController!
        DispatchQueue.global(qos: .userInitiated).sync {
            result = PersistenceController(inMemory: true)
        }
        let viewContext = result.container.viewContext
        for _ in 0..<10 {
            let newItem = Item(context: viewContext)
            newItem.timestamp = Date()
        }
        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
        return result
    }()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        if inMemory {
            let c = NSPersistentContainer(name: "MeditateRight")
            c.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
            let semaphore = DispatchSemaphore(value: 0)
            c.loadPersistentStores { _, error in
                if let error = error as NSError? { fatalError("Unresolved error \(error), \(error.userInfo)") }
                semaphore.signal()
            }
            semaphore.wait()
            c.viewContext.automaticallyMergesChangesFromParent = true
            container = c
        } else {
            let c = NSPersistentCloudKitContainer(name: "MeditateRight")
            c.loadPersistentStores(completionHandler: { (_, error) in
                if let error = error as NSError? { fatalError("Unresolved error \(error), \(error.userInfo)") }
            })
            c.viewContext.automaticallyMergesChangesFromParent = true
            container = c
        }
    }
}
