//
//  BookTrackerApp.swift
//  BookTracker
//
//  Created by Wesam Khallaf on 09/01/2026.
//

import SwiftUI
import SwiftData

@main
struct BookTrackerApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: Book.self)
    }
}
