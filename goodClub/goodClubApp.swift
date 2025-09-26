//
//  GoodClubApp.swift
//  GoodClub
//
//  Created by AI Assistant on 2025-01-24.
//

import SwiftUI

@main
struct goodClubApp: App {
    @StateObject private var habitManager = HabitManager()
    @StateObject private var aiAgent = AIAgent()

    init() {
        // Request notification permissions on app launch
        NotificationManager.shared.requestAuthorization()
        
        // Ensure notifications are scheduled even if permission was already granted
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            NotificationManager.shared.ensureNotificationsScheduled()
        }
    }

    var body: some Scene {
        WindowGroup {
            if UserDefaults.standard.bool(forKey: "onboardingCompleted") {
                ContentView()
                    .environmentObject(habitManager)
                    .environmentObject(aiAgent)
            } else {
                OnboardingView()
                    .environmentObject(habitManager)
                    .environmentObject(aiAgent)
            }
        }
    }
}