//
//  NotificationManager.swift
//  GoodClub
//
//  Created by AI Assistant on 2025-01-24.
//

import Foundation
import UserNotifications

class NotificationManager: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationManager()

    private let notificationHistoryKey = "notification_history"
    private var notificationHistory: [NotificationHistory] = []

    private override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
        notificationHistory = loadNotificationHistory()
    }

    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                print("Notification permission granted")
                // Schedule initial notifications when permission is granted
                DispatchQueue.main.async {
                    self.scheduleWeeklyReminders()
                }
            } else if let error = error {
                print("Notification permission denied: \(error.localizedDescription)")
            }
        }
    }

    func scheduleWeeklyReminders(habitManager: HabitManager, aiAgent: AIAgent) {
        // Remove existing notifications
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()

        // Get optimized times based on user patterns
        let optimizedTimes = getOptimizedNotificationTimes(habitManager: habitManager, aiAgent: aiAgent)

        // Morning reminder - focus on starting the day right
        scheduleSmartDailyReminder(
            title: "Good Morning! 🌅",
            body: "Time to start your day with healthy habits. Let's check off those goals!",
            hour: optimizedTimes.morningHour,
            identifier: "morning-reminder",
            isMorning: true,
            habitManager: habitManager,
            aiAgent: aiAgent
        )

        // Evening reminder - reflect on the day and complete remaining goals
        scheduleSmartDailyReminder(
            title: "Evening Check-in 🌙",
            body: "How did your day go? Time to wrap up your goals before bed.",
            hour: optimizedTimes.eveningHour,
            identifier: "evening-reminder",
            isMorning: false,
            habitManager: habitManager,
            aiAgent: aiAgent
        )

        // Schedule smart task-specific notifications
        scheduleSmartTaskNotifications(habitManager: habitManager, aiAgent: aiAgent)

        // Weekly reward reminder (Sunday 10 AM)
        scheduleWeeklyRewardReminder()
    }

    private func getOptimizedNotificationTimes(habitManager: HabitManager, aiAgent: AIAgent) -> (morningHour: Int, eveningHour: Int) {
        // Analyze user completion patterns to optimize notification times
        let taskPatterns = aiAgent.analyzeTaskCompletionPatterns(
            taskCompletions: habitManager.taskCompletions,
            categories: habitManager.categories
        )

        // Calculate optimal times based on completion patterns
        let morningTasks = taskPatterns.filter { pattern in
            // Consider tasks typically completed in morning hours (6-12)
            if let avgTime = pattern.averageCompletionTime {
                return avgTime >= 6 && avgTime <= 12
            }
            // Default morning categories
            return ["health", "mind", "productivity"].contains(pattern.categoryName.lowercased())
        }

        let eveningTasks = taskPatterns.filter { pattern in
            // Consider tasks typically completed in evening hours (18-22)
            if let avgTime = pattern.averageCompletionTime {
                return avgTime >= 18 && avgTime <= 22
            }
            // Default evening categories
            return ["love", "relaxation"].contains(pattern.categoryName.lowercased())
        }

        // Calculate weighted average for morning notifications
        var morningHour = 9 // Default
        if !morningTasks.isEmpty {
            let weightedSum = morningTasks.reduce(0.0) { sum, pattern in
                let weight = pattern.completionRate // Weight by completion rate
                return sum + (pattern.averageCompletionTime ?? 9.0) * weight
            }
            let totalWeight = morningTasks.reduce(0.0) { $0 + $1.completionRate }
            morningHour = totalWeight > 0 ? Int(weightedSum / totalWeight) : 9
            morningHour = max(7, min(11, morningHour)) // Keep between 7 AM and 11 AM
        }

        // Calculate weighted average for evening notifications
        var eveningHour = 20 // Default
        if !eveningTasks.isEmpty {
            let weightedSum = eveningTasks.reduce(0.0) { sum, pattern in
                let weight = pattern.completionRate // Weight by completion rate
                return sum + (pattern.averageCompletionTime ?? 20.0) * weight
            }
            let totalWeight = eveningTasks.reduce(0.0) { $0 + $1.completionRate }
            eveningHour = totalWeight > 0 ? Int(weightedSum / totalWeight) : 20
            eveningHour = max(18, min(22, eveningHour)) // Keep between 6 PM and 10 PM
        }

        return (morningHour, eveningHour)
    }

    private func scheduleSmartDailyReminder(title: String, body: String, hour: Int, identifier: String, isMorning: Bool, habitManager: HabitManager? = nil, aiAgent: AIAgent? = nil) {
        let content = UNMutableNotificationContent()
        content.title = title

        // Create a smarter body based on current progress and AI analysis
        let smartBody = createSmartNotificationBody(baseBody: body, isMorning: isMorning, habitManager: habitManager, aiAgent: aiAgent)
        content.body = smartBody
        content.sound = .default
        content.badge = 1

        // Create date components for the specified hour
        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = 0
        dateComponents.timeZone = TimeZone.current

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling \(identifier): \(error.localizedDescription)")
            } else {
                print("Scheduled \(identifier)")
            }
        }
    }

    private func createSmartNotificationBody(baseBody: String, isMorning: Bool, habitManager: HabitManager? = nil, aiAgent: AIAgent? = nil) -> String {
        // If we don't have habitManager, use basic messages
        guard let habitManager = habitManager else {
            return isMorning ?
                "Rise and shine! Your daily goals are waiting. Let's make today count! 🌅" :
                "Evening check-in: How did you do with your goals today? 🌙"
        }

        // Analyze today's progress to create personalized messages
        let today = Date()
        let completedToday = habitManager.categories.reduce(0) { total, category in
            total + habitManager.getCompletedHabitsCount(categoryName: category.name, date: today)
        }

        let totalPossibleToday = habitManager.categories.reduce(0) { total, category in
            total + category.habits.filter { $0.isEnabled }.count
        }

        let completionRate = totalPossibleToday > 0 ? Double(completedToday) / Double(totalPossibleToday) : 0

        // Generate AI-powered message based on progress and patterns
        if isMorning {
            if completionRate > 0.5 {
                // Doing well - encourage continuation
                return "Great start yesterday! Let's keep that momentum going today! 🌅"
            } else if completedToday == 0 {
                // Fresh start
                return "Fresh day, fresh opportunities! Ready to build some healthy habits? ✨"
            } else {
                // Moderate progress - gentle encouragement
                return "Good morning! You've got \(totalPossibleToday - completedToday) habits waiting for you today. 💪"
            }
        } else {
            if completionRate >= 0.8 {
                // Nearly complete - celebrate
                return "Amazing progress today! Just a few more to complete your goals. 🌟"
            } else if completionRate < 0.3 {
                // Struggling - gentle encouragement
                return "Evening check-in: There's still time to complete some goals tonight. You've got this! 🌙"
            } else {
                // Moderate - balanced message
                return "How did your day go? Time to finish up those remaining habits before bed. 💫"
            }
        }
    }

    private func scheduleSmartTaskNotifications(habitManager: HabitManager, aiAgent: AIAgent) {
        // Only schedule task-specific notifications if we have enough data (at least 7 days)
        guard habitManager.taskCompletions.count >= 20 else { // Rough estimate: 20 completions = ~7 days of data
            print("Not enough data for smart task notifications")
            return
        }

        // Analyze patterns and generate strategies
        let taskPatterns = aiAgent.analyzeTaskCompletionPatterns(
            taskCompletions: habitManager.taskCompletions,
            categories: habitManager.categories
        )

        // Load notification history
        let notificationHistory = loadNotificationHistory()

        // Only schedule notifications for tasks that need reminders
        for pattern in taskPatterns where shouldNotifyForTask(pattern, habitManager: habitManager) {
            let strategy = aiAgent.generateNotificationStrategy(for: pattern, notificationHistory: notificationHistory)

            // Only schedule if confidence is reasonable and user hasn't completed today
            if strategy.confidence > 0.4 {
                scheduleTaskSpecificNotification(
                    for: pattern.taskName,
                    categoryName: pattern.categoryName,
                    strategy: strategy,
                    habitManager: habitManager,
                    aiAgent: aiAgent
                )
            }
        }
    }

    private func shouldNotifyForTask(_ pattern: TaskCompletionPattern, habitManager: HabitManager) -> Bool {
        let today = Date()

        // Don't notify if task was already completed today
        let completedToday = habitManager.isHabitCompleted(
            habitId: getHabitId(for: pattern.taskName, categoryName: pattern.categoryName, habitManager: habitManager),
            date: today
        )
        if completedToday { return false }

        // Always notify for very low completion rate tasks (struggling users)
        if pattern.completionRate < 0.3 { return true }

        // Notify for broken streaks
        if pattern.streakLength == 0 && pattern.totalDays >= 3 { return true }

        // Don't notify for consistently completed tasks (low urgency)
        if pattern.completionRate > 0.8 && pattern.streakLength >= 3 { return false }

        // Moderate notification for inconsistent tasks
        return pattern.completionRate < 0.7
    }

    private func getHabitId(for taskName: String, categoryName: String, habitManager: HabitManager) -> UUID {
        // Find the habit ID for a given task
        guard let category = habitManager.categories.first(where: { $0.name == categoryName }),
              let habit = category.habits.first(where: { $0.name == taskName }) else {
            return UUID() // Fallback
        }
        return habit.id
    }

    private func scheduleTaskSpecificNotification(for taskName: String, categoryName: String, strategy: NotificationStrategy, habitManager: HabitManager, aiAgent: AIAgent) {
        let habitId = getHabitId(for: taskName, categoryName: categoryName, habitManager: habitManager)

        // Calculate current streak and days without completion
        let currentStreak = calculateCurrentStreak(for: habitId, habitManager: habitManager)
        let daysWithoutCompletion = calculateDaysWithoutCompletion(for: habitId, habitManager: habitManager)

        // Generate smart content
        let message = aiAgent.generateSmartNotificationContent(
            for: taskName,
            categoryName: categoryName,
            strategy: strategy,
            currentStreak: currentStreak,
            daysWithoutCompletion: daysWithoutCompletion
        )

        let content = UNMutableNotificationContent()
        content.title = "Habit Reminder"
        content.body = message
        content.sound = .default
        content.badge = 1

        // Add user info for tracking
        content.userInfo = [
            "taskName": taskName,
            "categoryName": categoryName,
            "habitId": habitId.uuidString,
            "notificationType": "task-specific"
        ]

        // Schedule at optimal time
        var dateComponents = DateComponents()
        dateComponents.hour = strategy.optimalHour
        dateComponents.minute = 0
        dateComponents.timeZone = TimeZone.current

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
        let identifier = "task-\(taskName.replacingOccurrences(of: " ", with: "-").lowercased())-\(Date().timeIntervalSince1970)"

        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling task notification for \(taskName): \(error.localizedDescription)")
            } else {
                print("Scheduled smart notification for \(taskName) at \(strategy.optimalHour):00")
                // Track this notification
                self.trackNotificationSent(identifier: identifier, taskName: taskName, categoryName: categoryName, message: message)
            }
        }
    }

    private func calculateCurrentStreak(for habitId: UUID, habitManager: HabitManager) -> Int {
        var streak = 0
        var currentDate = Date()

        // Check last 30 days
        for _ in 0..<30 {
            if habitManager.isHabitCompleted(habitId: habitId, date: currentDate) {
                streak += 1
                currentDate = Calendar.current.date(byAdding: .day, value: -1, to: currentDate)!
            } else {
                break
            }
        }

        return streak
    }

    private func calculateDaysWithoutCompletion(for habitId: UUID, habitManager: HabitManager) -> Int {
        var days = 0
        var currentDate = Date()

        // Check last 7 days
        for _ in 0..<7 {
            if !habitManager.isHabitCompleted(habitId: habitId, date: currentDate) {
                days += 1
                currentDate = Calendar.current.date(byAdding: .day, value: -1, to: currentDate)!
            } else {
                break
            }
        }

        return days
    }

    private func scheduleWeeklyRewardReminder() {
        let content = UNMutableNotificationContent()
        content.title = "Weekly Reset Complete! 🎉"
        content.body = "New week, fresh rewards! Check your inbox for any prizes waiting to be redeemed."
        content.sound = .default
        content.badge = 1

        // Sunday at 10 AM
        var dateComponents = DateComponents()
        dateComponents.weekday = 1 // Sunday
        dateComponents.hour = 10
        dateComponents.minute = 0
        dateComponents.timeZone = TimeZone.current

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "weekly-reward-reminder", content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling weekly reminder: \(error.localizedDescription)")
            } else {
                print("Scheduled weekly reward reminder")
            }
        }
    }

    func scheduleRewardEarnedNotification(rewardName: String) {
        let content = UNMutableNotificationContent()
        content.title = "Reward Earned! 🎁"
        content.body = "You've earned a \(rewardName)! Check your inbox to collect it."
        content.sound = .default
        content.badge = 1

        // Immediate notification
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(identifier: "reward-earned-\(UUID().uuidString)", content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling reward notification: \(error.localizedDescription)")
            }
        }
    }

    func scheduleProgressMilestoneNotification(completedCount: Int, totalCount: Int, categoryName: String) {
        let content = UNMutableNotificationContent()
        content.title = "Goal Progress! 🎯"
        content.body = "Great job! You've completed \(completedCount) of \(totalCount) \(categoryName.lowercased()) goals today."
        content.sound = .default
        content.badge = 1

        // Immediate notification
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(identifier: "progress-milestone-\(UUID().uuidString)", content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling progress notification: \(error.localizedDescription)")
            }
        }
    }

    func scheduleGoalCompletedNotification(categoryName: String) {
        let content = UNMutableNotificationContent()
        content.title = "Goal Achieved! 🌟"
        content.body = "Congratulations! You've completed all your \(categoryName.lowercased()) goals for today!"
        content.sound = .default
        content.badge = 1

        // Immediate notification
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(identifier: "goal-completed-\(UUID().uuidString)", content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling goal completion notification: \(error.localizedDescription)")
            }
        }
    }

    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
    }
    
    func checkNotificationStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            print("Notification Settings:")
            print("Authorization Status: \(settings.authorizationStatus.rawValue)")
            print("Alert Setting: \(settings.alertSetting.rawValue)")
            print("Sound Setting: \(settings.soundSetting.rawValue)")
            print("Badge Setting: \(settings.badgeSetting.rawValue)")
        }
        
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            print("\nPending Notifications (\(requests.count)):")
            for request in requests {
                print("- \(request.identifier): \(request.content.title)")
                if let trigger = request.trigger as? UNCalendarNotificationTrigger {
                    print("  Time: \(trigger.dateComponents.hour ?? 0):\(String(format: "%02d", trigger.dateComponents.minute ?? 0))")
                    if let timeZone = trigger.dateComponents.timeZone {
                        print("  Timezone: \(timeZone.identifier)")
                    }
                    print("  Repeats: \(trigger.repeats)")
                }
            }
        }
    }
    
    func scheduleAIWeeklyReminders(habitManager: HabitManager, aiAgent: AIAgent) {
        // Remove existing notifications
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()

        // Get optimized times based on user patterns
        let optimizedTimes = getOptimizedNotificationTimes(habitManager: habitManager, aiAgent: aiAgent)

        // Morning reminder - focus on starting the day right
        scheduleSmartDailyReminder(
            title: "Good Morning! 🌅",
            body: "Time to start your day with healthy habits. Let's check off those goals!",
            hour: optimizedTimes.morningHour,
            identifier: "morning-reminder",
            isMorning: true,
            habitManager: habitManager,
            aiAgent: aiAgent
        )

        // Evening reminder - reflect on the day and complete remaining goals
        scheduleSmartDailyReminder(
            title: "Evening Check-in 🌙",
            body: "How did your day go? Time to wrap up your goals before bed.",
            hour: optimizedTimes.eveningHour,
            identifier: "evening-reminder",
            isMorning: false,
            habitManager: habitManager,
            aiAgent: aiAgent
        )

        // Schedule smart task-specific notifications
        scheduleSmartTaskNotifications(habitManager: habitManager, aiAgent: aiAgent)

        // Weekly reward reminder (Sunday 10 AM)
        scheduleWeeklyRewardReminder()
    }

    // Legacy method for backward compatibility - schedules basic notifications without AI
    private func scheduleWeeklyReminders() {
        // Remove existing notifications
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()

        // Schedule basic notifications with default times
        scheduleSmartDailyReminder(
            title: "Good Morning! 🌅",
            body: "Time to start your day with healthy habits. Let's check off those goals!",
            hour: 9, // Default morning
            identifier: "morning-reminder",
            isMorning: true
        )

        scheduleSmartDailyReminder(
            title: "Evening Check-in 🌙",
            body: "How did your day go? Time to wrap up your goals before bed.",
            hour: 20, // Default evening
            identifier: "evening-reminder",
            isMorning: false
        )

        // Weekly reward reminder (Sunday 10 AM)
        scheduleWeeklyRewardReminder()
    }

    // Helper method for legacy scheduling (used in HabitManager)
    func scheduleBasicWeeklyReminders() {
        scheduleWeeklyReminders()
    }
    
    func ensureNotificationsScheduled() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            if settings.authorizationStatus == .authorized {
                // Check if we have any pending daily reminders
                UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
                    let hasReminders = requests.contains { request in
                        request.identifier == "morning-reminder" || request.identifier == "evening-reminder"
                    }
                    
                    if !hasReminders {
                        print("No daily reminders found, scheduling basic notifications...")
                        DispatchQueue.main.async {
                            self.scheduleBasicWeeklyReminders()
                        }
                    } else {
                        print("Daily reminders already scheduled")
                    }
                }
            } else {
                print("Notifications not authorized, status: \(settings.authorizationStatus.rawValue)")
            }
        }
    }

    // MARK: - Notification History Tracking

    private func loadNotificationHistory() -> [NotificationHistory] {
        if let data = UserDefaults.standard.data(forKey: notificationHistoryKey),
           let history = try? JSONDecoder().decode([NotificationHistory].self, from: data) {
            // Clean up old history (keep last 100 entries)
            let cleanedHistory = history.count > 100 ? Array(history.suffix(100)) : history
            return cleanedHistory
        }
        return []
    }

    private func saveNotificationHistory() {
        if let data = try? JSONEncoder().encode(notificationHistory) {
            UserDefaults.standard.set(data, forKey: notificationHistoryKey)
            UserDefaults.standard.synchronize()
        }
    }

    private func trackNotificationSent(identifier: String, taskName: String?, categoryName: String?, message: String) {
        let history = NotificationHistory(
            notificationId: identifier,
            taskName: taskName,
            categoryName: categoryName,
            scheduledDate: Date(),
            sentDate: Date(),
            tapped: false,
            dismissed: false,
            messageContent: message
        )

        notificationHistory.append(history)
        saveNotificationHistory()
    }

    private func trackNotificationResponse(identifier: String, tapped: Bool) {
        if let index = notificationHistory.firstIndex(where: { $0.notificationId == identifier }) {
            notificationHistory[index].tapped = tapped
            notificationHistory[index].dismissed = !tapped
            saveNotificationHistory()
        }
    }

    func getNotificationHistory(for taskName: String? = nil, categoryName: String? = nil) -> [NotificationHistory] {
        return notificationHistory.filter { history in
            if let task = taskName, history.taskName != task { return false }
            if let category = categoryName, history.categoryName != category { return false }
            return true
        }
    }

    // MARK: - UNUserNotificationCenterDelegate

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        // Show notification even when app is in foreground
        completionHandler([.banner, .sound, .badge])
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        // Handle notification tap
        let identifier = response.notification.request.identifier

        // Track notification response
        let tapped = response.actionIdentifier == UNNotificationDefaultActionIdentifier
        trackNotificationResponse(identifier: identifier, tapped: tapped)

        if identifier == "morning-reminder" || identifier == "evening-reminder" {
            // Could navigate to daily habits view
            print("Daily reminder tapped: \(identifier)")
        } else if identifier == "weekly-reward-reminder" {
            // Could navigate to inbox/rewards view
            print("Weekly reward reminder tapped")
        } else if identifier.hasPrefix("task-") {
            // Task-specific notification
            let userInfo = response.notification.request.content.userInfo
            if let taskName = userInfo["taskName"] as? String,
               let categoryName = userInfo["categoryName"] as? String {
                print("Task notification tapped: \(taskName) in \(categoryName)")
                // Could navigate to specific task or category
            }
        }

        completionHandler()
    }
    
    // MARK: - Debug & Testing Methods
    
    func scheduleTestNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Test Notification 🔔"
        content.body = "This is a test to verify notifications are working correctly."
        content.sound = .default
        content.badge = 1

        // Schedule for 5 seconds from now
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 5, repeats: false)
        let request = UNNotificationRequest(identifier: "test-notification-\(UUID().uuidString)", content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling test notification: \(error.localizedDescription)")
            } else {
                print("Test notification scheduled for 5 seconds from now")
            }
        }
    }

    // MARK: - AI System Testing

    func testAISystem(habitManager: HabitManager, aiAgent: AIAgent) {
        print("🧪 Testing AI Notification System...")

        // Test pattern analysis
        let patterns = aiAgent.analyzeTaskCompletionPatterns(
            taskCompletions: habitManager.taskCompletions,
            categories: habitManager.categories
        )
        print("📊 Analyzed \(patterns.count) task patterns")

        // Test notification strategies
        let notificationHistory = loadNotificationHistory()
        for pattern in patterns.prefix(3) { // Test first 3 patterns
            let strategy = aiAgent.generateNotificationStrategy(for: pattern, notificationHistory: notificationHistory)
            print("🎯 Strategy for '\(pattern.taskName)': Hour \(strategy.optimalHour), Confidence: \(String(format: "%.2f", strategy.confidence))")
        }

        // Test optimal timing calculation
        let timing = getOptimizedNotificationTimes(habitManager: habitManager, aiAgent: aiAgent)
        print("⏰ Optimal notification times - Morning: \(timing.morningHour):00, Evening: \(timing.eveningHour):00")

        // Test smart message generation
        if let firstPattern = patterns.first {
            let strategy = aiAgent.generateNotificationStrategy(for: firstPattern, notificationHistory: notificationHistory)
            let message = aiAgent.generateSmartNotificationContent(
                for: firstPattern.taskName,
                categoryName: firstPattern.categoryName,
                strategy: strategy,
                currentStreak: firstPattern.streakLength,
                daysWithoutCompletion: 0
            )
            print("💬 Sample smart message: \"\(message)\"")
        }

        print("✅ AI System test completed successfully!")
    }
}
