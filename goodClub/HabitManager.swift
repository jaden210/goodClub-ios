//
//  HabitManager.swift
//  GoodClub
//
//  Created by AI Assistant on 2025-01-24.
//

import Foundation
import SwiftUI
import Combine
import WidgetKit

class HabitManager: ObservableObject {
    @Published var categories: [HabitCategory] = []
    @Published var taskCompletions: [TaskCompletion] = []
    @Published var availableRewards: [Reward] = []
    @Published var earnedRewards: [EarnedReward] = []
    @Published var rewardSettings: RewardSettings = RewardSettings()
    @Published var weeklyRewardProgress: WeeklyRewardProgress?

    private let categoriesKey = "habit_categories"
    private let taskCompletionsKey = "task_completions"
    private let availableRewardsKey = "available_rewards"
    private let earnedRewardsKey = "earned_rewards"
    private let rewardSettingsKey = "reward_settings"
    private let weeklyRewardProgressKey = "weekly_reward_progress"
    
    // Legacy keys for migration
    private let legacyCompletionsKey = "habit_completions"
    
    init() {
        print("🚀 HabitManager init started")
        loadData()
        setupDefaultCategories()
        cleanupOrphanedTaskCompletions()
        performWeeklyResetIfNeeded()
        checkWeeklyProgressRewardsOnLaunch()
        
        // Ensure data is shared with watch app on initialization
        saveData()
        
        // Test app group access
        testAppGroupAccess()
        
        print("✅ HabitManager init completed with \(categories.count) categories")
    }
    
    private func testAppGroupAccess() {
        guard let sharedDefaults = UserDefaults(suiteName: "group.com.goodclub.shared") else {
            print("❌ Cannot access app group 'group.com.goodclub.shared'")
            return
        }
        
        // Test write
        sharedDefaults.set("test_value_\(Date().timeIntervalSince1970)", forKey: "test_key")
        sharedDefaults.synchronize()
        
        // Test read
        if let testValue = sharedDefaults.string(forKey: "test_key") {
            print("✅ App group access working: \(testValue)")
        } else {
            print("❌ App group write/read failed")
        }
    }

    // Temporary method to reset to new default habits
    func resetToNewDefaults() {
        // Clear all saved data
        UserDefaults.standard.removeObject(forKey: categoriesKey)
        UserDefaults.standard.removeObject(forKey: taskCompletionsKey)
        UserDefaults.standard.removeObject(forKey: legacyCompletionsKey)
        UserDefaults.standard.removeObject(forKey: availableRewardsKey)
        UserDefaults.standard.removeObject(forKey: earnedRewardsKey)
        UserDefaults.standard.removeObject(forKey: rewardSettingsKey)
        UserDefaults.standard.removeObject(forKey: weeklyRewardProgressKey)
        UserDefaults.standard.removeObject(forKey: "lastWeeklyReset")

        // Reload fresh defaults
        categories = []
        taskCompletions = []
        availableRewards = []
        earnedRewards = []
        rewardSettings = RewardSettings()
        weeklyRewardProgress = nil
        setupDefaultCategories()
        saveData()
    }

    func updateRewardSettings(_ settings: RewardSettings) {
        rewardSettings = settings
        saveData()
    }
    
    // MARK: - Default Categories Setup
    
    static func getDefaultCategoryTemplates() -> [HabitCategory] {
        return [
            HabitCategory(
                name: "Health",
                color: .healthGreen,
                icon: "cross.fill",
                targetCount: 4,
                habits: [
                    Habit(name: "Don't eat before 9 AM", description: "Start your day properly"),
                    Habit(name: "Have a healthy Lunch", description: "Nutritious midday meal"),
                    Habit(name: "Homecooked Dinner", description: "Prepare dinner at home"),
                    Habit(name: "Don't eat after 7pm", description: "No late night eating"),
                    Habit(name: "No Snacks", description: "Avoid unnecessary snacking"),
                    Habit(name: "No Treats", description: "Skip desserts and treats"),
                    Habit(name: "Drink at least 8 glasses of water", description: "Stay hydrated"),
                    Habit(name: "Sleep for 7-9 hours", description: "Get proper rest")
                ]
            ),
            HabitCategory(
                name: "Love",
                color: .loveRed,
                icon: "heart.fill",
                targetCount: 3,
                habits: [
                    Habit(name: "Give Affection", description: "Show intimate love and care"),
                    Habit(name: "Ask for Affection", description: "Express your desires"),
                    Habit(name: "Sexy Time", description: "Have an intimate connection with a partner"),
                    Habit(name: "Sext", description: "Share private intimate moments"),
                    Habit(name: "Be a Tease", description: "Playful affection"),
                    Habit(name: "Go on a Date", description: "Quality time together"),
                    Habit(name: "Give a genuine compliment to your partner", description: "Express appreciation"),
                    Habit(name: "Spend 10 minutes cuddling or holding hands", description: "Physical affection")
                ]
            ),
            HabitCategory(
                name: "Body",
                color: .bodyBlue,
                icon: "figure.run",
                targetCount: 2,
                habits: [
                    Habit(name: "Go to the Gym", description: "Strength training workout"),
                    Habit(name: "Go on a Walk", description: "Daily walking exercise"),
                    Habit(name: "Go on a Bike Ride", description: "Cycling activity"),
                    Habit(name: "Outdoor Activity with someone", description: "Fresh air exercise with others"),
                    Habit(name: "Act of Service", description: "Help others through physical activity"),
                    Habit(name: "Do 10 minutes of stretching exercises", description: "Improve flexibility"),
                    Habit(name: "Achieve 10,000 steps in a day", description: "Daily movement goal")
                ]
            ),
            HabitCategory(
                name: "Mind",
                color: .mindPurple,
                icon: "brain",
                targetCount: 3,
                habits: [
                    Habit(name: "No phone 30min in morning", description: "Start day mindfully"),
                    Habit(name: "No phone 30 min before bed", description: "Wind down peacefully"),
                    Habit(name: "Do something for yourself", description: "Self-care activity"),
                    Habit(name: "Don't talk or act out of anger", description: "Practice patience and positivity"),
                    Habit(name: "No bad thoughts", description: "Keep your mind clean for the whole day"),
                    Habit(name: "Call someone you love", description: "Connect with loved ones"),
                    Habit(name: "Initiate a prayer", description: "Spiritual practice"),
                    Habit(name: "Read a book or article for 20 minutes", description: "Expand your knowledge"),
                    Habit(name: "Practice 5 minutes of deep breathing exercises", description: "Mindfulness practice")
                ]
            ),
            HabitCategory(
                name: "Productivity",
                color: .productivityOrange,
                icon: "chart.bar.fill",
                targetCount: 3,
                habits: [
                    Habit(name: "Make a to-do list for the day", description: "Plan your day"),
                    Habit(name: "Finish one priority task from your list", description: "Focus on what matters"),
                    Habit(name: "Spend 15 minutes consuming educational content", description: "Continuous learning"),
                    Habit(name: "Spend 10 minutes organizing one area of your home or workspace", description: "Create order"),
                    Habit(name: "Set a timer for 25 minutes of focused work without distractions", description: "Get into a flow state"),
                    Habit(name: "Review your daily achievements before bed", description: "Reflect on progress"),
                    Habit(name: "Respond to all pending emails or messages", description: "Clear communication backlog = clear mind")
                ]
            ),
            HabitCategory(
                name: "Relaxation",
                color: .relaxationCyan,
                icon: "moon.stars.fill",
                targetCount: 3,
                habits: [
                    Habit(name: "Meditate for 10 minutes using an app or timer", description: "Mental clarity"),
                    Habit(name: "Spend 15 minutes outside in a park or garden", description: "Touch some grass"),
                    Habit(name: "Dedicate 20 minutes to a personal hobby like reading or crafting", description: "Creative expression"),
                    Habit(name: "Write three things you're grateful for in a journal", description: "Gratitude practice"),
                    Habit(name: "Listen to your favorite playlist for at least 15 minutes", description: "Enjoy music"),
                    Habit(name: "Take a 15-minute warm bath or shower", description: "Relaxing ritual"),
                    Habit(name: "Do 10 minutes of gentle yoga poses", description: "Body-mind connection")
                ]
            )
        ]
    }

    func setCategoriesFromOnboarding(_ newCategories: [HabitCategory]) {
        let oldCategoryNames = Set(categories.map { $0.name })
        let newCategoryNames = Set(newCategories.map { $0.name })
        let removedCategories = oldCategoryNames.subtracting(newCategoryNames)
        
        categories = newCategories
        
        // Clean up data for removed categories
        if !removedCategories.isEmpty {
            cleanupRemovedCategories(removedCategories)
        }
        
        saveData()
        
        // Force immediate widget update for category changes
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: .categoriesUpdated, object: nil)
            WidgetCenter.shared.reloadAllTimelines()
        }
    }

    private func setupDefaultCategories() {
        if categories.isEmpty {
            categories = HabitManager.getDefaultCategoryTemplates()

            availableRewards = [
                Reward(name: "Free Dessert", categoryName: "Health", iconName: "birthday.cake"),
                Reward(name: "Free Diet Coke", categoryName: "Love", iconName: "cup.and.saucer"),
                Reward(name: "Free Back Tickles", categoryName: "Body", iconName: "hand.raised"),
                Reward(name: "Free Dessert", categoryName: "Mind", iconName: "birthday.cake"),
                Reward(name: "Extra Screen Time", categoryName: "Productivity", iconName: "tv"),
                Reward(name: "Skip a Chore", categoryName: "Relaxation", iconName: "sparkles")
            ]

            saveData()
        }
    }
    
    // MARK: - Data Persistence
    
    private func saveData() {
        // Save categories
        if let categoriesData = try? JSONEncoder().encode(categories) {
            UserDefaults.standard.set(categoriesData, forKey: categoriesKey)
        }

        // Save task completions using new simple system
        if let completionsData = try? JSONEncoder().encode(taskCompletions) {
            UserDefaults.standard.set(completionsData, forKey: taskCompletionsKey)
        }

        // Save rewards and settings
        if let rewardsData = try? JSONEncoder().encode(availableRewards) {
            UserDefaults.standard.set(rewardsData, forKey: availableRewardsKey)
        }

        if let earnedRewardsData = try? JSONEncoder().encode(earnedRewards) {
            UserDefaults.standard.set(earnedRewardsData, forKey: earnedRewardsKey)
        }

        if let rewardSettingsData = try? JSONEncoder().encode(rewardSettings) {
            UserDefaults.standard.set(rewardSettingsData, forKey: rewardSettingsKey)
        }

        if let weeklyProgressData = try? JSONEncoder().encode(weeklyRewardProgress) {
            UserDefaults.standard.set(weeklyProgressData, forKey: weeklyRewardProgressKey)
        }

        // Share data with widget and watch app
        shareDataWithWidget()
        shareDataWithWatchApp()

        UserDefaults.standard.synchronize()
    }

    // MARK: - Widget and Watch Data Sharing
    
    // Public method to manually force widget data sharing (for debugging)
    func forceWidgetUpdate() {
        print("🔄 Manual widget update requested")
        shareDataWithWidget()
    }

    private func shareDataWithWidget() {
        print("🔄 shareDataWithWidget called")
        
        guard let sharedDefaults = UserDefaults(suiteName: "group.com.goodclub.shared") else {
            print("❌ FAILED to create shared UserDefaults with app group 'group.com.goodclub.shared'")
            print("❌ App group entitlement is not properly configured!")
            print("❌ Widget will not receive data until app group is fixed")
            return
        }
        
        let widgetCategories = createWidgetCategories()
        print("📊 Created \(widgetCategories.count) widget categories:")
        for category in widgetCategories {
            print("   - \(category.name): \(category.completedCount)/\(category.targetCount) (\(category.iconName))")
        }
        
        do {
            let data = try JSONEncoder().encode(widgetCategories)
            print("🔍 JSON data to write: \(data.count) bytes")
            print("🔍 First category as JSON: \(String(data: data, encoding: .utf8)?.prefix(200) ?? "invalid")")
            
            sharedDefaults.set(data, forKey: "widget_categories")
            let syncResult = sharedDefaults.synchronize()
            print("🔍 UserDefaults.synchronize() result: \(syncResult)")
            
            // Verify data was written immediately
            if let verifyData = sharedDefaults.data(forKey: "widget_categories") {
                print("✅ Data verification: \(verifyData.count) bytes found in shared defaults")
                
                // Try to decode it back to verify integrity
                if let decodedCategories = try? JSONDecoder().decode([WidgetCategory].self, from: verifyData) {
                    print("✅ Data integrity verified: \(decodedCategories.count) categories decoded")
                    print("   First category: \(decodedCategories.first?.name ?? "none")")
                } else {
                    print("❌ Data integrity failed - cannot decode back to WidgetCategory array")
                }
            } else {
                print("❌ Data verification failed - no data found after writing")
            }
            
            // Force widget to reload with new data
            DispatchQueue.main.async {
                WidgetCenter.shared.reloadAllTimelines()
                print("🔄 Requested widget timeline reload on main thread")
            }
        } catch {
            print("❌ Failed to encode widget categories: \(error)")
        }
    }
    
    private func shareDataWithWatchApp() {
        print("📤 Sharing data with watch app...")
        let sharedDefaults = UserDefaults(suiteName: "group.com.goodclub.shared")
        
        print("📊 Main app has \(categories.count) categories, \(taskCompletions.count) completions")
        
        // Convert categories to watch format for easier decoding
        let watchCategories = categories.map { category in
            return [
                "id": category.id.uuidString,
                "name": category.name,
                "colorName": nameForColor(category.color),
                "icon": category.icon,
                "targetCount": category.targetCount,
                "habits": category.habits.map { habit in
                    return [
                        "id": habit.id.uuidString,
                        "name": habit.name,
                        "description": habit.description,
                        "isCustom": habit.isCustom,
                        "isEnabled": habit.isEnabled
                    ]
                },
                "isCustom": category.isCustom
            ]
        }
        
        // Share categories
        if let categoriesData = try? JSONSerialization.data(withJSONObject: watchCategories) {
            sharedDefaults?.set(categoriesData, forKey: categoriesKey)
            print("✅ Shared \(watchCategories.count) categories (\(categoriesData.count) bytes)")
        } else {
            print("❌ Failed to serialize categories for watch app")
        }
        
        // Convert task completions to simpler format
        let watchCompletions = taskCompletions.map { completion in
            return [
                "taskName": completion.taskName,
                "categoryName": completion.categoryName,
                "date": completion.date,
                "isCompleted": completion.isCompleted
            ]
        }
        
        // Share task completions
        if let completionsData = try? JSONSerialization.data(withJSONObject: watchCompletions) {
            sharedDefaults?.set(completionsData, forKey: taskCompletionsKey)
            print("✅ Shared \(watchCompletions.count) completions (\(completionsData.count) bytes)")
        } else {
            print("❌ Failed to serialize completions for watch app")
        }
    }
    
    private func nameForColor(_ color: Color) -> String {
        switch color {
        case Color.healthGreen: return "health"
        case Color.loveRed: return "love"
        case Color.bodyBlue: return "body"
        case Color.mindPurple: return "mind"
        case Color.productivityOrange: return "productivity"
        case Color.relaxationCyan: return "relaxation"
        default: return "health"
        }
    }
    
    private func loadDataFromWatchApp() {
        guard let sharedDefaults = UserDefaults(suiteName: "group.com.goodclub.shared") else { return }
        
        // Check if watch app has updated task completions
        if let completionsData = sharedDefaults.data(forKey: taskCompletionsKey),
           let completionsJSON = try? JSONSerialization.jsonObject(with: completionsData) as? [[String: Any]] {
            
            let watchCompletions = completionsJSON.compactMap { completionDict -> TaskCompletion? in
                guard let taskName = completionDict["taskName"] as? String,
                      let categoryName = completionDict["categoryName"] as? String,
                      let date = completionDict["date"] as? String,
                      let isCompleted = completionDict["isCompleted"] as? Bool else {
                    return nil
                }
                
                return TaskCompletion(
                    taskName: taskName,
                    categoryName: categoryName,
                    date: date,
                    isCompleted: isCompleted
                )
            }
            
            // Only update if the data is different (to avoid loops)
            if watchCompletions.count != taskCompletions.count || 
               !watchCompletions.allSatisfy({ watchCompletion in
                   taskCompletions.contains { mainCompletion in
                       mainCompletion.taskName == watchCompletion.taskName &&
                       mainCompletion.categoryName == watchCompletion.categoryName &&
                       mainCompletion.date == watchCompletion.date &&
                       mainCompletion.isCompleted == watchCompletion.isCompleted
                   }
               }) {
                taskCompletions = watchCompletions
                saveData() // Save to main app storage
            }
        }
    }

    private func createWidgetCategories() -> [WidgetCategory] {
        print("📋 Creating widget categories from \(categories.count) total categories")
        
        let result: [WidgetCategory] = categories.compactMap { category -> WidgetCategory? in
            let enabledHabits = category.habits.filter { $0.isEnabled }
            print("   Category '\(category.name)': \(enabledHabits.count) enabled habits out of \(category.habits.count)")
            
            // Only include categories with enabled habits
            guard !enabledHabits.isEmpty else {
                print("   ⏭️ Skipping '\(category.name)' - no enabled habits")
                return nil
            }
            
            let completed = getCompletedHabitsCount(categoryName: category.name, date: Date())
            let target = category.targetCount
            let percentage = target > 0 ? (Double(completed) / Double(target)) * 100 : 0
            
            print("   ✅ Including '\(category.name)': \(completed)/\(target) completed")

            return WidgetCategory(
                id: category.id,
                name: category.name,
                colorHex: colorHexFromCategory(category),
                iconName: category.icon,
                completedCount: completed,
                targetCount: target,
                percentage: percentage
            )
        }
        
        print("📱 Final widget categories: \(result.count)")
        return result
    }

    private func colorHexFromCategory(_ category: HabitCategory) -> String {
        // Try to match common colors first
        switch category.color {
        case Color.healthGreen: return "10B981"
        case Color.loveRed: return "EC4899"
        case Color.bodyBlue: return "3B82F6"
        case Color.mindPurple: return "8B5CF6"
        case Color.productivityOrange: return "F97316"
        case Color.relaxationCyan: return "06B6D4"
        case Color.purple: return "8B5CF6"
        case Color.pink: return "EC4899"
        case Color.indigo: return "6366F1"
        case Color.teal: return "14B8A6"
        case Color.mint: return "10B981"
        case Color.brown: return "92400E"
        case Color.gray: return "6B7280"
        default: 
            // For custom colors that don't match predefined ones, extract RGB values
            let uiColor = UIColor(category.color)
            var red: CGFloat = 0
            var green: CGFloat = 0
            var blue: CGFloat = 0
            var alpha: CGFloat = 0
            
            if uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha) {
                let r = Int(red * 255)
                let g = Int(green * 255)
                let b = Int(blue * 255)
                return String(format: "%02X%02X%02X", r, g, b)
            }
            
            return "10B981" // Fallback to health green
        }
    }


    private func loadData() {
        // Load categories
        if let categoriesData = UserDefaults.standard.data(forKey: categoriesKey) {
            if let loadedCategories = try? JSONDecoder().decode([HabitCategory].self, from: categoriesData) {
                categories = loadedCategories
            } else {
                // Clear incompatible categories data from older app versions
                UserDefaults.standard.removeObject(forKey: categoriesKey)
            }
        }

        // Load task completions using new simple system
        if let completionsData = UserDefaults.standard.data(forKey: taskCompletionsKey),
           let loadedCompletions = try? JSONDecoder().decode([TaskCompletion].self, from: completionsData) {
            taskCompletions = loadedCompletions
        } else {
            // Try to migrate from legacy system
            migrateLegacyCompletions()
        }
        
        // Also check for updates from watch app
        loadDataFromWatchApp()

        // Load rewards and settings
        if let rewardsData = UserDefaults.standard.data(forKey: availableRewardsKey),
           let loadedRewards = try? JSONDecoder().decode([Reward].self, from: rewardsData) {
            availableRewards = loadedRewards
        }

        if let earnedRewardsData = UserDefaults.standard.data(forKey: earnedRewardsKey),
           let loadedEarnedRewards = try? JSONDecoder().decode([EarnedReward].self, from: earnedRewardsData) {
            earnedRewards = loadedEarnedRewards
        }

        if let rewardSettingsData = UserDefaults.standard.data(forKey: rewardSettingsKey),
           let loadedRewardSettings = try? JSONDecoder().decode(RewardSettings.self, from: rewardSettingsData) {
            rewardSettings = loadedRewardSettings
        }

        if let weeklyProgressData = UserDefaults.standard.data(forKey: weeklyRewardProgressKey),
           let loadedWeeklyProgress = try? JSONDecoder().decode(WeeklyRewardProgress.self, from: weeklyProgressData) {
            weeklyRewardProgress = loadedWeeklyProgress
        }
    }
    
    // MARK: - Migration Methods
    
    private func migrateLegacyCompletions() {
        // Try to migrate from the old system
        guard let legacyData = UserDefaults.standard.data(forKey: legacyCompletionsKey),
              let legacyCompletions = try? JSONDecoder().decode([HabitCompletion].self, from: legacyData) else {
            print("📂 No legacy completions to migrate")
            return
        }
        
        print("🔄 Migrating \(legacyCompletions.count) legacy completions...")
        
        var migratedCompletions: [TaskCompletion] = []
        
        for completion in legacyCompletions {
            // Find the habit name from current categories
            if let habit = findHabitById(completion.habitId),
               let category = findCategoryForHabit(completion.habitId) {
                let taskCompletion = TaskCompletion(
                    taskName: habit.name,
                    categoryName: category.name,
                    date: completion.date.toDateString(),
                    isCompleted: completion.isCompleted
                )
                migratedCompletions.append(taskCompletion)
            }
        }
        
        taskCompletions = migratedCompletions
        print("✅ Migrated \(migratedCompletions.count) completions to new system")
        
        // Save the migrated data and clear legacy data
        saveData()
        UserDefaults.standard.removeObject(forKey: legacyCompletionsKey)
    }
    
    
    private func findHabitById(_ habitId: UUID) -> Habit? {
        for category in categories {
            if let habit = category.habits.first(where: { $0.id == habitId }) {
                return habit
            }
        }
        return nil
    }
    
    private func findCategoryForHabit(_ habitId: UUID) -> HabitCategory? {
        for category in categories {
            if category.habits.contains(where: { $0.id == habitId }) {
                return category
            }
        }
        return nil
    }
    
    // MARK: - Task Completion Methods (New System)
    
    func toggleHabitCompletion(habitId: UUID, date: Date) {
        // Find the habit and category by ID
        guard let habit = findHabitById(habitId),
              let category = findCategoryForHabit(habitId),
              habit.isEnabled else {  // Only allow completion for enabled tasks
            return
        }
        
        let dateString = date.toDateString()
        
        // Check if completion already exists
        if let existingIndex = taskCompletions.firstIndex(where: { 
            $0.taskName == habit.name && 
            $0.categoryName == category.name && 
            $0.date == dateString 
        }) {
            // Toggle existing completion
            let wasCompleted = taskCompletions[existingIndex].isCompleted
            taskCompletions[existingIndex] = TaskCompletion(
                taskName: habit.name,
                categoryName: category.name,
                date: dateString,
                isCompleted: !wasCompleted
            )
        } else {
            // Add new completion
            taskCompletions.append(TaskCompletion(
                taskName: habit.name,
                categoryName: category.name,
                date: dateString,
                isCompleted: true
            ))
        }
        
        // Send progress notifications
        sendProgressNotifications(for: category, date: date)

        checkForRewards()
        saveData()
        
        // Force immediate widget update for task completion
        DispatchQueue.main.async {
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
    
    func isHabitCompleted(habitId: UUID, date: Date) -> Bool {
        // Find the habit and category by ID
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
    
    func getTotalHabitsCount(categoryName: String) -> Int {
        guard let category = categories.first(where: { $0.name == categoryName }) else { return 0 }
        return category.habits.filter { $0.isEnabled }.count
    }
    
    func isDateReadOnly(_ date: Date) -> Bool {
        let calendar = Calendar.current
        let now = Date()
        let daysDifference = calendar.dateComponents([.day], from: calendar.startOfDay(for: date), to: calendar.startOfDay(for: now)).day ?? 0
        return daysDifference > 3
    }
    
    func didMeetGoal(categoryName: String, date: Date) -> Bool {
        guard let category = categories.first(where: { $0.name == categoryName }) else { return false }
        let completedCount = getCompletedHabitsCount(categoryName: categoryName, date: date)
        return completedCount >= category.targetCount
    }
    
    private func checkForRewards() {
        // Check weekly progress rewards (only reward logic now)
        checkForWeeklyProgressRewards()
    }

    private func sendProgressNotifications(for category: HabitCategory, date: Date) {
        let completedCount = getCompletedHabitsCount(categoryName: category.name, date: date)

        // Check progress completion
        let progressPercent = Double(completedCount) / Double(category.targetCount)

        if progressPercent == 1.0 {
            // Category goal completed!
        }
    }

    private func checkWeeklyProgressRewardsOnLaunch() {
        // Only check if rewards are enabled and there are enabled cheat rewards
        guard rewardSettings.isEnabled && !rewardSettings.enabledCheatRewards.isEmpty else { return }

        let calendar = Calendar.current
        let now = Date()
        let startOfWeek = now.startOfWeek()

        // Initialize weekly progress if needed
        if weeklyRewardProgress == nil || !calendar.isDate(weeklyRewardProgress!.weekStartDate, inSameDayAs: startOfWeek) {
            weeklyRewardProgress = WeeklyRewardProgress(weekStartDate: startOfWeek)
        }

        guard let progress = weeklyRewardProgress else { return }

        // Calculate total possible tasks for the week (sum of daily targets × 7)
        let totalPossibleTasks = categories.reduce(0) { $0 + ($1.targetCount * 7) }

        // Calculate total completed tasks this week
        var totalCompletedThisWeek = 0
        for dayOffset in 0..<7 {
            if let date = calendar.date(byAdding: .day, value: dayOffset, to: startOfWeek) {
                for category in categories {
                    totalCompletedThisWeek += getCompletedHabitsCount(categoryName: category.name, date: date)
                }
            }
        }

        // Update progress
        weeklyRewardProgress?.totalWeeklyTasksCompleted = totalCompletedThisWeek

        // Check for half progress reward (50% completion)
        let halfProgressThreshold = Int(Double(totalPossibleTasks) * 0.5)
        if totalCompletedThisWeek >= halfProgressThreshold && !progress.halfProgressRewardEarned {
            awardWeeklyCheatReward(isHalfProgress: true)
            weeklyRewardProgress?.halfProgressRewardEarned = true
        }

        // Check for full progress reward (80% completion)
        let fullProgressThreshold = Int(Double(totalPossibleTasks) * 0.8)
        if totalCompletedThisWeek >= fullProgressThreshold && !progress.fullProgressRewardEarned {
            awardWeeklyCheatReward(isHalfProgress: false)
            weeklyRewardProgress?.fullProgressRewardEarned = true
        }

        saveData()
    }

    private func checkForWeeklyProgressRewards() {
        // Only check if rewards are enabled and there are enabled cheat rewards
        guard rewardSettings.isEnabled && !rewardSettings.enabledCheatRewards.isEmpty else { return }

        let calendar = Calendar.current
        let now = Date()
        let startOfWeek = now.startOfWeek()

        // Initialize weekly progress if needed
        if weeklyRewardProgress == nil || !calendar.isDate(weeklyRewardProgress!.weekStartDate, inSameDayAs: startOfWeek) {
            weeklyRewardProgress = WeeklyRewardProgress(weekStartDate: startOfWeek)
        }

        guard let progress = weeklyRewardProgress else { return }

        // Calculate total possible tasks for the week (sum of daily targets × 7)
        let totalPossibleTasks = categories.reduce(0) { $0 + ($1.targetCount * 7) }

        // Calculate total completed tasks this week
        var totalCompletedThisWeek = 0
        for dayOffset in 0..<7 {
            if let date = calendar.date(byAdding: .day, value: dayOffset, to: startOfWeek) {
                for category in categories {
                    totalCompletedThisWeek += getCompletedHabitsCount(categoryName: category.name, date: date)
                }
            }
        }

        // Update progress
        weeklyRewardProgress?.totalWeeklyTasksCompleted = totalCompletedThisWeek

        // Check for half progress reward (50% completion)
        let halfProgressThreshold = Int(Double(totalPossibleTasks) * 0.5)
        if totalCompletedThisWeek >= halfProgressThreshold && !progress.halfProgressRewardEarned {
            awardWeeklyCheatReward(isHalfProgress: true)
            weeklyRewardProgress?.halfProgressRewardEarned = true
        }

        // Check for full progress reward (80% completion)
        let fullProgressThreshold = Int(Double(totalPossibleTasks) * 0.8)
        if totalCompletedThisWeek >= fullProgressThreshold && !progress.fullProgressRewardEarned {
            awardWeeklyCheatReward(isHalfProgress: false)
            weeklyRewardProgress?.fullProgressRewardEarned = true
        }

        saveData()
    }

    private func awardWeeklyCheatReward(isHalfProgress: Bool) {
        // Get available enabled cheat rewards that haven't been earned this week
        let availableEnabledRewards = rewardSettings.enabledCheatRewards.filter { cheatReward in
            !earnedRewards.contains { earned in
                earned.name == cheatReward.name &&
                Calendar.current.isDate(earned.earnedDate, equalTo: Date(), toGranularity: .weekOfYear)
            }
        }

        guard !availableEnabledRewards.isEmpty else { return }

        // Select a random reward from available ones
        let selectedReward = availableEnabledRewards.randomElement()!

        // Create earned reward
        let earnedReward = EarnedReward(
            rewardId: selectedReward.id,
            name: selectedReward.name,
            categoryName: selectedReward.category,
            iconName: selectedReward.iconName,
            earnedDate: Date()
        )

        earnedRewards.append(earnedReward)

        // Schedule notification
        let rewardType = isHalfProgress ? "Half Progress" : "Full Progress"
        NotificationManager.shared.scheduleRewardEarnedNotification(rewardName: selectedReward.name)

        print("Awarded weekly \(rewardType.lowercased()) reward: \(selectedReward.name)")
    }
    
    func resetDailyProgress() {
        let todayString = Date().toDateString()
        taskCompletions.removeAll { completion in
            completion.date == todayString
        }
        saveData()
    }

    func redeemReward(_ earnedReward: EarnedReward, notes: String? = nil) {
        if let index = earnedRewards.firstIndex(where: { $0.id == earnedReward.id }) {
            earnedRewards[index].redeemedDate = Date()
            earnedRewards[index].notes = notes
            saveData()
        }
    }

    func resetWeeklyRewards() {
        let calendar = Calendar.current
        let now = Date()
        let startOfWeek = now.startOfWeek()

        // Remove unredeemed rewards from previous weeks
        earnedRewards.removeAll { earnedReward in
            !earnedReward.isRedeemed &&
            calendar.component(.weekOfYear, from: earnedReward.earnedDate) != calendar.component(.weekOfYear, from: startOfWeek)
        }

        saveData()
    }

    private func performWeeklyResetIfNeeded() {
        let calendar = Calendar.current
        let now = Date()
        let startOfWeek = now.startOfWeek()

        // Check if we need to reset (if current week is different from last reset week)
        let lastResetKey = "lastWeeklyReset"
        let lastResetDate = UserDefaults.standard.object(forKey: lastResetKey) as? Date

        if let lastReset = lastResetDate {
            // Only reset if we're in a new week
            if calendar.component(.weekOfYear, from: lastReset) != calendar.component(.weekOfYear, from: startOfWeek) {
                performWeeklyReset()
                UserDefaults.standard.set(startOfWeek, forKey: lastResetKey)
            }
        } else {
            // First time - set the reset date
            UserDefaults.standard.set(startOfWeek, forKey: lastResetKey)
        }
    }

    private func performWeeklyReset() {
        // Reset weekly rewards (keep only redeemed ones)
        resetWeeklyRewards()

        // Reset weekly progress for new week
        let startOfWeek = Date().startOfWeek()
        weeklyRewardProgress = WeeklyRewardProgress(weekStartDate: startOfWeek)

        // Schedule notifications for the new week
        NotificationManager.shared.scheduleBasicWeeklyReminders()

        print("Weekly reset performed - new week started!")
    }

    func getUnredeemedRewardsCount() -> Int {
        earnedRewards.filter { !$0.isRedeemed }.count
    }

    func getWeeklyProgress() -> [String: Int] {
        return getWeeklyProgress(for: Date())
    }

    func getWeeklyProgress(for date: Date) -> [String: Int] {
        return getWeeklyProgress(for: date, daysLimit: 7)
    }

    func getWeeklyProgress(for date: Date, daysLimit: Int) -> [String: Int] {
        let calendar = Calendar.current
        let startOfWeek = date.startOfWeek()
        var progress: [String: Int] = [:]

        for category in categories {
            var totalCompleted = 0
            for dayOffset in 0..<min(daysLimit, 7) {
                if let date = calendar.date(byAdding: .day, value: dayOffset, to: startOfWeek) {
                    totalCompleted += getCompletedHabitsCount(categoryName: category.name, date: date)
                }
            }
            progress[category.name] = totalCompleted
        }

        return progress
    }

    func getWeeklyStats() -> (totalTasks: Int, completedTasks: Int, percentage: Double) {
        return getWeeklyStats(for: Date())
    }

    func getWeeklyStats(for date: Date) -> (totalTasks: Int, completedTasks: Int, percentage: Double) {
        let progress = getWeeklyProgress(for: date)
        let totalPossible = categories.reduce(0) { $0 + ($1.targetCount * 7) }
        let totalCompleted = progress.values.reduce(0, +)
        let percentage = totalPossible > 0 ? Double(totalCompleted) / Double(totalPossible) * 100 : 0

        return (totalPossible, totalCompleted, percentage)
    }
    
    // MARK: - Custom Category Management
    
    func createCustomCategory(name: String, color: Color, icon: String, targetCount: Int, habits: [Habit] = []) {
        let customCategory = HabitCategory(
            name: name,
            color: color,
            icon: icon,
            targetCount: targetCount,
            habits: habits,
            isCustom: true
        )
        
        categories.append(customCategory)
        saveData()
        
        // Trigger UI update
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: .categoriesUpdated, object: nil)
        }
    }
    
    func updateCustomCategory(_ categoryId: UUID, name: String, color: Color, icon: String, targetCount: Int, habits: [Habit]) {
        guard let index = categories.firstIndex(where: { $0.id == categoryId && $0.isCustom }) else {
            return
        }
        
        let updatedCategory = HabitCategory(
            name: name,
            color: color,
            icon: icon,
            targetCount: targetCount,
            habits: habits,
            isCustom: true
        )
        
        // Update task completions to reflect new category name if it changed
        let oldCategoryName = categories[index].name
        if oldCategoryName != name {
            updateTaskCompletionsCategoryName(from: oldCategoryName, to: name)
        }
        
        categories[index] = updatedCategory
        saveData()
        
        // Trigger UI update
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: .categoriesUpdated, object: nil)
        }
    }
    
    func deleteCustomCategory(_ categoryId: UUID) {
        guard let index = categories.firstIndex(where: { $0.id == categoryId && $0.isCustom }) else {
            return
        }
        
        let categoryName = categories[index].name
        
        // Remove the category
        categories.remove(at: index)
        
        // Clean up associated data
        cleanupRemovedCategories(Set([categoryName]))
        
        saveData()
        
        // Trigger UI update
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: .categoriesUpdated, object: nil)
        }
    }
    
    func addCustomTaskToCategory(_ categoryId: UUID, taskName: String, taskDescription: String) {
        guard let index = categories.firstIndex(where: { $0.id == categoryId }) else {
            return
        }
        
        let newTask = Habit(name: taskName, description: taskDescription, isCustom: true, isEnabled: true)
        var updatedHabits = categories[index].habits
        updatedHabits.append(newTask)
        
        let updatedCategory = HabitCategory(
            name: categories[index].name,
            color: categories[index].color,
            icon: categories[index].icon,
            targetCount: categories[index].targetCount,
            habits: updatedHabits,
            isCustom: categories[index].isCustom
        )
        
        categories[index] = updatedCategory
        saveData()
        
        // Trigger UI update
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: .categoriesUpdated, object: nil)
        }
    }
    
    func updateCustomTask(_ categoryId: UUID, taskId: UUID, newName: String, newDescription: String) {
        guard let categoryIndex = categories.firstIndex(where: { $0.id == categoryId }),
              let taskIndex = categories[categoryIndex].habits.firstIndex(where: { $0.id == taskId && $0.isCustom }) else {
            return
        }
        
        let oldTaskName = categories[categoryIndex].habits[taskIndex].name
        let currentEnabled = categories[categoryIndex].habits[taskIndex].isEnabled
        var updatedHabits = categories[categoryIndex].habits
        updatedHabits[taskIndex] = Habit(name: newName, description: newDescription, isCustom: true, isEnabled: currentEnabled)
        
        let updatedCategory = HabitCategory(
            name: categories[categoryIndex].name,
            color: categories[categoryIndex].color,
            icon: categories[categoryIndex].icon,
            targetCount: categories[categoryIndex].targetCount,
            habits: updatedHabits,
            isCustom: categories[categoryIndex].isCustom
        )
        
        // Update task completions to reflect new task name if it changed
        if oldTaskName != newName {
            updateTaskCompletionsTaskName(categoryName: categories[categoryIndex].name, from: oldTaskName, to: newName)
        }
        
        categories[categoryIndex] = updatedCategory
        saveData()
        
        // Trigger UI update
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: .categoriesUpdated, object: nil)
        }
    }
    
    func deleteCustomTask(_ categoryId: UUID, taskId: UUID) {
        guard let categoryIndex = categories.firstIndex(where: { $0.id == categoryId }),
              categoryIndex < categories.count,
              let taskIndex = categories[categoryIndex].habits.firstIndex(where: { $0.id == taskId && $0.isCustom }),
              taskIndex < categories[categoryIndex].habits.count else {
            print("Warning: Attempted to delete task with invalid indices")
            return
        }
        
        let taskName = categories[categoryIndex].habits[taskIndex].name
        let categoryName = categories[categoryIndex].name
        
        var updatedHabits = categories[categoryIndex].habits
        updatedHabits.remove(at: taskIndex)
        
        let updatedCategory = HabitCategory(
            name: categories[categoryIndex].name,
            color: categories[categoryIndex].color,
            icon: categories[categoryIndex].icon,
            targetCount: max(1, min(categories[categoryIndex].targetCount, updatedHabits.count)), // Adjust target count
            habits: updatedHabits,
            isCustom: categories[categoryIndex].isCustom
        )
        
        // Remove task completions for the deleted task
        taskCompletions.removeAll { completion in
            completion.categoryName == categoryName && completion.taskName == taskName
        }
        
        categories[categoryIndex] = updatedCategory
        saveData()
        
        // Trigger UI update
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: .categoriesUpdated, object: nil)
        }
    }
    
    func toggleTaskEnabled(_ categoryId: UUID, taskId: UUID) {
        guard let categoryIndex = categories.firstIndex(where: { $0.id == categoryId }),
              let taskIndex = categories[categoryIndex].habits.firstIndex(where: { $0.id == taskId }) else {
            return
        }
        
        let task = categories[categoryIndex].habits[taskIndex]
        var updatedHabits = categories[categoryIndex].habits
        updatedHabits[taskIndex] = Habit(
            name: task.name, 
            description: task.description, 
            isCustom: task.isCustom, 
            isEnabled: !task.isEnabled
        )
        
        let updatedCategory = HabitCategory(
            name: categories[categoryIndex].name,
            color: categories[categoryIndex].color,
            icon: categories[categoryIndex].icon,
            targetCount: categories[categoryIndex].targetCount,
            habits: updatedHabits,
            isCustom: categories[categoryIndex].isCustom
        )
        
        categories[categoryIndex] = updatedCategory
        saveData()
        
        // Trigger UI update
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: .categoriesUpdated, object: nil)
        }
    }
    
    private func updateTaskCompletionsCategoryName(from oldName: String, to newName: String) {
        for i in 0..<taskCompletions.count {
            if taskCompletions[i].categoryName == oldName {
                taskCompletions[i] = TaskCompletion(
                    taskName: taskCompletions[i].taskName,
                    categoryName: newName,
                    date: taskCompletions[i].date,
                    isCompleted: taskCompletions[i].isCompleted
                )
            }
        }
    }
    
    private func updateTaskCompletionsTaskName(categoryName: String, from oldName: String, to newName: String) {
        for i in 0..<taskCompletions.count {
            if taskCompletions[i].categoryName == categoryName && taskCompletions[i].taskName == oldName {
                taskCompletions[i] = TaskCompletion(
                    taskName: newName,
                    categoryName: categoryName,
                    date: taskCompletions[i].date,
                    isCompleted: taskCompletions[i].isCompleted
                )
            }
        }
    }
    
    func getAvailableColors() -> [Color] {
        return [
            .healthGreen, .loveRed, .bodyBlue, .mindPurple, 
            .productivityOrange, .relaxationCyan,
            .purple, .pink, .indigo, .teal, .mint, .brown, .gray
        ]
    }
    
    func getAvailableIcons() -> [String] {
        return [
            "star.fill", "heart.fill", "bolt.fill", "leaf.fill", "flame.fill",
            "moon.stars.fill", "sun.max.fill", "cloud.fill", "drop.fill", "snowflake",
            "bicycle", "figure.run", "dumbbell.fill", "book.fill", "pencil",
            "music.note", "camera.fill", "gamecontroller.fill", "tv.fill", "phone.fill",
            "envelope.fill", "folder.fill", "trash.fill", "gear", "bell.fill",
            "chart.line.uptrend.xyaxis", "target", "checkmark.circle.fill", "plus.circle.fill", "minus.circle.fill"
        ]
    }
    
    // MARK: - Category Management
    
    private func cleanupOrphanedTaskCompletions() {
        // Get all current task names and categories
        let allCurrentTasks = Set(categories.flatMap { category in
            category.habits.map { habit in
                "\(category.name):\(habit.name)"
            }
        })
        
        let orphanedCompletions = taskCompletions.filter { completion in
            !allCurrentTasks.contains("\(completion.categoryName):\(completion.taskName)")
        }
        
        if !orphanedCompletions.isEmpty {
            taskCompletions.removeAll { completion in
                !allCurrentTasks.contains("\(completion.categoryName):\(completion.taskName)")
            }
            saveData()
        }
    }
    
    private func cleanupRemovedCategories(_ removedCategoryNames: Set<String>) {
        // Remove task completions for removed categories
        taskCompletions.removeAll { completion in
            removedCategoryNames.contains(completion.categoryName)
        }
        
        // Remove earned rewards for removed categories
        earnedRewards.removeAll { reward in
            removedCategoryNames.contains(reward.categoryName)
        }
        
        // Remove available rewards for removed categories
        availableRewards.removeAll { reward in
            removedCategoryNames.contains(reward.categoryName)
        }
        
        print("Cleaned up data for removed categories: \(removedCategoryNames)")
    }
    
    func getCategoryHistory(categoryName: String, days: Int = 30) -> [Date: Int] {
        let calendar = Calendar.current
        let endDate = calendar.startOfDay(for: Date())
        var history: [Date: Int] = [:]
        
        for dayOffset in 0..<days {
            if let date = calendar.date(byAdding: .day, value: -dayOffset, to: endDate) {
                let completed = getCompletedHabitsCount(categoryName: categoryName, date: date)
                history[date] = completed
            }
        }
        
        return history
    }
    
}

// MARK: - Notification Extension

extension Notification.Name {
    static let categoriesUpdated = Notification.Name("categoriesUpdated")
}
