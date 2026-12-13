//
//  AppDelegate.swift
//  Recall
//
//  Created by Filbert Naldo Wijaya on 03/09/26.
//

import UIKit
import SwiftData

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    let modelContainer: ModelContainer = {
        let schema = Schema([Flashcard.self, ReviewLog.self])
        let config = ModelConfiguration(schema: schema)
        return try! ModelContainer(for: schema, configurations: [config])
    }()
    
    lazy var cardRepository = CardRepository(modelContext: modelContainer.mainContext)
    
    lazy var dictionaryService: DictionaryServiceProtocol = DictionaryService(
        apiKeys: MeriamWebsterAPIKeys (
            learnersDictionaryKey: "5bbd22d0-dfb4-41ff-944d-c8f895f8cb9c",
            collegiateThesaurusKey: "18b582af-551f-4a79-845b-bc9e5b39300d"
        )
    )

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Override point for customization after application launch.
        DemoDataSeeder.seedIfNeeded(modelContext: modelContainer.mainContext)
        return true
    }

    // MARK: UISceneSession Lifecycle

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        // Called when a new scene session is being created.
        // Use this method to select a configuration to create the new scene with.
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        // Called when the user discards a scene session.
        // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
        // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
    }


}

