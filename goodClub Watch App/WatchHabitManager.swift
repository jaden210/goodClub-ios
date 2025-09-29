//
//  WatchHabitManager.swift
//  goodClub Watch App
//
//  Created by AI Assistant on 2025-01-26.
//

import Foundation
import SwiftUI
import Combine

class WatchHabitManager: ObservableObject {
    @Published var categories: [WatchHabitCategory] = []
    @Published var taskCompletions: [WatchTaskCompletion] = []
    
    private let sharedDefaults = UserDefaults(suiteName: "group.com.goodclub.shared")
    private let taskCompletionsKey = "task_completions"
    private let categoriesKey = "habit_categories"
    
    init() {
        setupDataSync()
        // Add some test data if nothing is available
        if categories.isEmpty {
            addTestDataIfNeeded()
        }
    }
    
    // MARK: - Data Loading and Syncing
    
    func loadData() {
        print("🔄 WatchHabitManager: Starting data load...")
        loadCategories()
        loadTaskCompletions()
        print("✅ WatchHabitManager: Data load complete. Categories: \(categories.count), Completions: \(taskCompletions.count)")
    }
    
    private func setupDataSync() {
        // Listen for changes from the main app
        NotificationCenter.default.addObserver(
            forName: UserDefaults.didChangeNotification,
            object: sharedDefaults,
            queue: .main
        ) { [weak self] _ in
            self?.loadData()
        }
    }
    
    private func loadCategories() {
        print("📂 Loading categories from shared defaults...")
        
        guard let sharedDefaults = sharedDefaults else {
            print("❌ No shared defaults available")
            return
        }
        
        guard let categoriesData = sharedDefaults.data(forKey: categoriesKey) else {
            print("❌ No categories data found in shared defaults")
            return
        }
        
        print("📄 Found categories data: \(categoriesData.count) bytes")
        
        guard let categoriesJSON = try? JSONSerialization.jsonObject(with: categoriesData) as? [[String: Any]] else {
            print("❌ Failed to parse categories JSON")
            return
        }
        
        print("🎯 Parsed \(categoriesJSON.count) categories from JSON")
        
        categories = categoriesJSON.compactMap { categoryDict in
            guard let idString = categoryDict["id"] as? String,
                  let id = UUID(uuidString: idString),
                  let name = categoryDict["name"] as? String,
                  let colorName = categoryDict["colorName"] as? String,
                  let icon = categoryDict["icon"] as? String,
                  let targetCount = categoryDict["targetCount"] as? Int,
                  let habitsArray = categoryDict["habits"] as? [[String: Any]] else {
                return nil
            }
            
            let habits = habitsArray.compactMap { habitDict -> WatchHabit? in
                guard let habitIdString = habitDict["id"] as? String,
                      let habitId = UUID(uuidString: habitIdString),
                      let habitName = habitDict["name"] as? String,
                      let habitDescription = habitDict["description"] as? String,
                      let isCustom = habitDict["isCustom"] as? Bool,
                      let isEnabled = habitDict["isEnabled"] as? Bool else {
                    return nil
                }
                
                return WatchHabit(
                    id: habitId,
                    name: habitName,
                    description: habitDescription,
                    isCustom: isCustom,
                    isEnabled: isEnabled
                )
            }
            
            let isCustom = categoryDict["isCustom"] as? Bool ?? false
            
            return WatchHabitCategory(
                id: id,
                name: name,
                colorHex: colorHexFromName(colorName),
                icon: icon,
                targetCount: targetCount,
                habits: habits,
                isCustom: isCustom
            )
        }
    }
    
    private func colorHexFromName(_ name: String) -> String {
        switch name {
        case "health": return "10B981"
        case "love": return "EC4899"
        case "body": return "3B82F6"
        case "mind": return "8B5CF6"
        case "productivity": return "F97316"
        case "relaxation": return "06B6D4"
        default: return "10B981"
        }
    }
    
    private func loadTaskCompletions() {
        guard let sharedDefaults = sharedDefaults,
              let completionsData = sharedDefaults.data(forKey: taskCompletionsKey),
              let completionsJSON = try? JSONSerialization.jsonObject(with: completionsData) as? [[String: Any]] else {
            print("Failed to load task completions from shared defaults")
            return
        }
        
        taskCompletions = completionsJSON.compactMap { completionDict in
            guard let taskName = completionDict["taskName"] as? String,
                  let categoryName = completionDict["categoryName"] as? String,
                  let date = completionDict["date"] as? String,
                  let isCompleted = completionDict["isCompleted"] as? Bool else {
                return nil
            }
            
            return WatchTaskCompletion(
                taskName: taskName,
                categoryName: categoryName,
                date: date,
                isCompleted: isCompleted
            )
        }
    }
    
    // MARK: - Task Completion Methods
    
    func toggleHabitCompletion(habitId: UUID, date: Date) {
        // Find the habit and category by ID
        guard let habit = findHabitById(habitId),
              let category = findCategoryForHabit(habitId),
              habit.isEnabled else {
            return
        }
        
        let dateString = date.toDateString()
        
        // Update local state
        if let existingIndex = taskCompletions.firstIndex(where: { 
            $0.taskName == habit.name && 
            $0.categoryName == category.name && 
            $0.date == dateString 
        }) {
            // Toggle existing completion
            let wasCompleted = taskCompletions[existingIndex].isCompleted
            taskCompletions[existingIndex] = WatchTaskCompletion(
                taskName: habit.name,
                categoryName: category.name,
                date: dateString,
                isCompleted: !wasCompleted
            )
        } else {
            // Add new completion
            taskCompletions.append(WatchTaskCompletion(
                taskName: habit.name,
                categoryName: category.name,
                date: dateString,
                isCompleted: true
            ))
        }
        
        // Sync back to main app
        syncTaskCompletionsToMainApp()
    }
    
    private func syncTaskCompletionsToMainApp() {
        // Convert to simple format for sharing
        let completionsArray = taskCompletions.map { completion in
            return [
                "taskName": completion.taskName,
                "categoryName": completion.categoryName,
                "date": completion.date,
                "isCompleted": completion.isCompleted
            ]
        }
        
        // Save to shared defaults
        if let data = try? JSONSerialization.data(withJSONObject: completionsArray) {
            sharedDefaults?.set(data, forKey: taskCompletionsKey)
        }
    }
    
    // MARK: - Helper Methods
    
    private func findHabitById(_ habitId: UUID) -> WatchHabit? {
        for category in categories {
            if let habit = category.habits.first(where: { $0.id == habitId }) {
                return habit
            }
        }
        return nil
    }
    
    private func findCategoryForHabit(_ habitId: UUID) -> WatchHabitCategory? {
        for category in categories {
            if category.habits.contains(where: { $0.id == habitId }) {
                return category
            }
        }
        return nil
    }
    
    func isHabitCompleted(habitId: UUID, date: Date) -> Bool {
        guard let habit = findHabitById(habitId),
              let category = findCategoryForHabit(habitId) else {
            return false
        }
        
        let dateString = date.toDateString()
        
        return taskCompletions.contains { completion in
            completion.taskName == habit.name &&
            completion.categoryName == category.name &&
            completion.date == dateString &&
            completion.isCompleted
        }
    }
    
    func getCompletedHabitsCount(categoryName: String, date: Date) -> Int {
        let dateString = date.toDateString()
        
        return taskCompletions.filter { completion in
            completion.categoryName == categoryName &&
            completion.date == dateString &&
            completion.isCompleted
        }.count
    }
    
    func getTodaysEnabledHabits() -> [WatchHabit] {
        return categories.flatMap { category in
            category.habits.filter { $0.isEnabled }
        }
    }
    
    func getTodaysProgress() -> (completed: Int, total: Int) {
        let today = Date()
        let enabledHabits = getTodaysEnabledHabits()
        let completedCount = enabledHabits.filter { habit in
            isHabitCompleted(habitId: habit.id, date: today)
        }.count
        
        return (completed: completedCount, total: enabledHabits.count)
    }
    
    // MARK: - Test Data (for debugging)
    
    private func addTestDataIfNeeded() {
        print("🧪 Adding test data for watch app...")
        
        let testCategory = WatchHabitCategory(
            id: UUID(),
            name: "Health",
            colorHex: "10B981",
            icon: "apple.logo",
            targetCount: 3,
            habits: [
                WatchHabit(
                    id: UUID(),
                    name: "Drink Water",
                    description: "Stay hydrated",
                    isCustom: false,
                    isEnabled: true
                ),
                WatchHabit(
                    id: UUID(),
                    name: "Take Vitamins",
                    description: "Daily supplements",
                    isCustom: false,
                    isEnabled: true
                ),
                WatchHabit(
                    id: UUID(),
                    name: "Walk 10k Steps",
                    description: "Daily movement goal",
                    isCustom: false,
                    isEnabled: true
                )
            ],
            isCustom: false
        )
        
        categories = [testCategory]
        print("✅ Added test category with \(testCategory.habits.count) habits")
    }
    
    func getCategoryProgress(for categoryName: String, date: Date) -> (completed: Int, target: Int) {
        guard let category = categories.first(where: { $0.name == categoryName }) else {
            return (0, 0)
        }
        
        let completed = getCompletedHabitsCount(categoryName: categoryName, date: date)
        return (completed: completed, target: category.targetCount)
    }
}

// MARK: - Date Extension
extension Date {
    func toDateString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: self)
    }
}
