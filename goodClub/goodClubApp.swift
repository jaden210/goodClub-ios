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
    @State private var deepLinkCategory: String?

    init() {
        // Request notification permissions on app launch
        NotificationManager.shared.requestAuthorization()

        // Ensure notifications are scheduled even if permission was already granted
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            NotificationManager.shared.ensureNotificationsScheduled()
        }
    }

    // Method to schedule AI-driven notifications (called after data is loaded)
    func scheduleSmartNotifications(habitManager: HabitManager, aiAgent: AIAgent) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            NotificationManager.shared.scheduleAIWeeklyReminders(habitManager: habitManager, aiAgent: aiAgent)
        }
    }

    var body: some Scene {
        WindowGroup {
            if UserDefaults.standard.bool(forKey: "onboardingCompleted") {
                ContentView(deepLinkCategory: $deepLinkCategory)
                    .environmentObject(habitManager)
                    .environmentObject(aiAgent)
                    .onOpenURL { url in
                        handleDeepLink(url)
                    }
            } else {
                OnboardingView()
                    .environmentObject(habitManager)
                    .environmentObject(aiAgent)
            }
        }
    }

    private func handleDeepLink(_ url: URL) {
        guard url.scheme == "goodclub", url.host == "category" else { return }
        let categoryName = url.pathComponents.last?.removingPercentEncoding ?? ""
        print("🧭 Deep link received: \(url.absoluteString) -> category: '\(categoryName)'")
        deepLinkCategory = categoryName
    }
}