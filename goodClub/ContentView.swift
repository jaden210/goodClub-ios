//
//  ContentView.swift
//  GoodClub
//
//  Created by AI Assistant on 2025-01-24.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var habitManager: HabitManager
    @EnvironmentObject var aiAgent: AIAgent
    @State private var selectedDate = Date()
    @Binding var deepLinkCategory: String?
    @State private var selectedTab = 0

    private var topCategoryColor: Color {
        habitManager.categories
            .map { category in
                let completed = habitManager.getWeeklyProgress(for: selectedDate)[category.name] ?? 0
                let target = category.targetCount * 7
                let percentage = target > 0 ? (Double(completed) / Double(target)) * 100 : 0
                return (category: category, percentage: percentage)
            }
            .sorted { $0.percentage > $1.percentage }
            .first?.category.color ?? .blue
    }

    private var weeklyProgressPercentage: Double {
        let calendar = Calendar.current
        let startOfWeek = selectedDate.startOfWeek()
        let today = Date()

        // Determine how many days to include in the calculation
        var daysToInclude = 7
        if calendar.isDate(startOfWeek, equalTo: today.startOfWeek(), toGranularity: .weekOfYear) {
            // This is the current week, only count up to today
            let weekday = calendar.component(.weekday, from: today)
            // weekday is 1 (Sunday) to 7 (Saturday), convert to 1-7 range starting Monday
            let adjustedWeekday = weekday == 1 ? 7 : weekday - 1
            daysToInclude = adjustedWeekday
        }

        // Calculate stats for the specified number of days
        let progress = habitManager.getWeeklyProgress(for: selectedDate, daysLimit: daysToInclude)
        let totalPossible = habitManager.categories.reduce(0) { $0 + ($1.targetCount * daysToInclude) }
        let totalCompleted = progress.values.reduce(0, +)
        let percentage = totalPossible > 0 ? Double(totalCompleted) / Double(totalPossible) * 100 : 0

        return percentage
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            // Home Tab
            NavigationStack {
                DailyHabitsView(selectedDate: $selectedDate)
                    .environmentObject(habitManager)
                    .environmentObject(aiAgent)
            }
            .tabItem {
                Image(systemName: "paperplane.fill")
                Text("Tasks")
            }
            .tag(0)

            // Progress Tab
            NavigationStack {
                WeekProgressView(selectedDate: $selectedDate, scrollToCategory: deepLinkCategory)
                    .environmentObject(habitManager)
            }
            .tabItem {
                Image(systemName: "heart.badge.bolt.fill")
                Text("Summary")
            }
            .tag(1)

            // Rewards Tab
            NavigationStack {
                InboxView()
                    .environmentObject(habitManager)
                    .badge(habitManager.getUnredeemedRewardsCount() > 0 ? "\(habitManager.getUnredeemedRewardsCount())" : nil)
            }
            .tabItem {
                Image(systemName: "gift.fill")
                Text("Rewards")
            }
            .tag(2)
        }
        .tabViewStyle(.sidebarAdaptable) // Automatically adapts to sidebar on larger screens
        .tint(topCategoryColor) // Use top category color for accent
        .onChange(of: deepLinkCategory) { _, newCategory in
            print("📱 ContentView deepLinkCategory changed: '\(newCategory ?? "nil")'")
            if newCategory != nil {
                print("📱 Switching to Tasks tab")
                selectedTab = 0 // Switch to Tasks tab
                // Clear the deep link after processing
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    print("📱 Clearing deep link category")
                    deepLinkCategory = nil
                }
            }
        }
        .onAppear {
            // Schedule AI-driven notifications when the main view appears
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                NotificationManager.shared.scheduleAIWeeklyReminders(habitManager: habitManager, aiAgent: aiAgent)
            }

            // Test the AI system (remove this in production)
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                NotificationManager.shared.testAISystem(habitManager: habitManager, aiAgent: aiAgent)
            }
        }
    }
}


struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView(deepLinkCategory: .constant(nil))
            .environmentObject(HabitManager())
            .environmentObject(AIAgent())
    }
}