//
//  goodClubApp.swift
//  goodClub Watch App
//
//  Created by AI Assistant on 2025-01-26.
//

import SwiftUI

@main
struct goodClub_Watch_AppApp: App {
    @StateObject private var habitManager = WatchHabitManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(habitManager)
        }
    }
}

