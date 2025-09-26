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

    private override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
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

    func scheduleWeeklyReminders() {
        // Remove existing notifications
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()

        // Get optimized times based on user patterns
        let optimizedTimes = getOptimizedNotificationTimes()

        // Morning reminder - focus on starting the day right
        scheduleSmartDailyReminder(
            title: "Good Morning! 🌅",
            body: "Time to start your day with healthy habits. Let's check off those goals!",
            hour: optimizedTimes.morningHour,
            identifier: "morning-reminder",
            isMorning: true
        )

        // Evening reminder - reflect on the day and complete remaining goals
        scheduleSmartDailyReminder(
            title: "Evening Check-in 🌙",
            body: "How did your day go? Time to wrap up your goals before bed.",
            hour: optimizedTimes.eveningHour,
            identifier: "evening-reminder",
            isMorning: false
        )

        // Weekly reward reminder (Sunday 10 AM)
        scheduleWeeklyRewardReminder()
    }

    private func getOptimizedNotificationTimes() -> (morningHour: Int, eveningHour: Int) {
        // Analyze user completion patterns to optimize notification times
        // For now, use default times, but this could be enhanced with user behavior analysis

        // Default times: 9 AM morning, 8 PM evening
        let defaultMorningHour = 9
        let defaultEveningHour = 20

        // TODO: Implement pattern analysis based on historical completion data
        // Could analyze when users typically complete their first/last goals

        return (defaultMorningHour, defaultEveningHour)
    }

    private func scheduleSmartDailyReminder(title: String, body: String, hour: Int, identifier: String, isMorning: Bool) {
        let content = UNMutableNotificationContent()
        content.title = title

        // Create a smarter body based on current progress
        let smartBody = createSmartNotificationBody(baseBody: body, isMorning: isMorning)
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

    private func createSmartNotificationBody(baseBody: String, isMorning: Bool) -> String {
        // Create motivational messages that encourage habit formation
        // Note: Real-time progress checking would require more complex implementation
        // For now, we'll use encouraging, general messages

        if isMorning {
            let morningMessages = [
                "Rise and shine! Your daily goals are waiting. Let's make today count! 🌅",
                "Good morning! Start your day by checking off those healthy habits! 💪",
                "Fresh day, fresh opportunities! Time to tackle your goals! ✨",
                "Morning motivation: Small actions today, big results tomorrow! 🚀"
            ]
            return morningMessages.randomElement() ?? baseBody
        } else {
            let eveningMessages = [
                "Evening check-in: How did you do with your goals today? 🌙",
                "Wind down by completing any remaining tasks. You've got this! 💫",
                "End your day strong! Check off those final goals before bed. 🌟",
                "Reflection time: Review your progress and celebrate your wins! 🎉"
            ]
            return eveningMessages.randomElement() ?? baseBody
        }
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
    
    func ensureNotificationsScheduled() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            if settings.authorizationStatus == .authorized {
                // Check if we have any pending daily reminders
                UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
                    let hasReminders = requests.contains { request in
                        request.identifier == "morning-reminder" || request.identifier == "evening-reminder"
                    }
                    
                    if !hasReminders {
                        print("No daily reminders found, scheduling notifications...")
                        DispatchQueue.main.async {
                            self.scheduleWeeklyReminders()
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

    // MARK: - UNUserNotificationCenterDelegate

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        // Show notification even when app is in foreground
        completionHandler([.banner, .sound, .badge])
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        // Handle notification tap
        let identifier = response.notification.request.identifier

        if identifier == "morning-reminder" || identifier == "evening-reminder" {
            // Could navigate to daily habits view
            print("Daily reminder tapped: \(identifier)")
        } else if identifier == "weekly-reward-reminder" {
            // Could navigate to inbox/rewards view
            print("Weekly reward reminder tapped")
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
}
