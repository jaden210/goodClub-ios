//
//  AIAgent.swift
//  GoodClub
//
//  Created by AI Assistant on 2025-01-24.
//

import Foundation
import Combine
import HealthKit

class AIAgent: ObservableObject {
    @Published var insights: [String] = []
    @Published var isAnalyzing = false

    private let openAIKey = Config.openAIAPIKey

    func analyzeHealthData(healthManager: HealthManager) {
        guard !isAnalyzing else { return }
        guard Config.isOpenAIEnabled else {
            // Provide fallback insights when OpenAI is not configured
            insights = [
                "Great job staying active! Keep up the momentum.",
                "Your consistency is building healthy habits.",
                "Every step counts towards your wellness goals."
            ]
            return
        }
        isAnalyzing = true

        // Prepare health data summary
        let dataSummary = createHealthDataSummary(healthManager: healthManager)

        // In a real app, you would call an AI API here
        // For now, we'll simulate AI analysis with predefined insights
        simulateAIAnalysis(dataSummary: dataSummary)
    }
    
    func generateMotivationalMessage(for categoryName: String, completion: @escaping (String) -> Void) {
        // In a real app, this would call an AI API
        // For now, we'll generate contextual motivational messages
        DispatchQueue.global(qos: .userInitiated).async {
            let message = self.generateCategoryMessage(for: categoryName)
            DispatchQueue.main.async {
                completion(message)
            }
        }
    }

    // MARK: - AI Notification Analysis

    func analyzeTaskCompletionPatterns(taskCompletions: [TaskCompletion], categories: [HabitCategory]) -> [TaskCompletionPattern] {
        var patterns: [TaskCompletionPattern] = []

        // Group completions by task
        let taskGroups = Dictionary(grouping: taskCompletions) { "\($0.categoryName):\($0.taskName)" }

        for (taskKey, completions) in taskGroups {
            let components = taskKey.split(separator: ":", maxSplits: 1).map(String.init)
            guard components.count == 2 else { continue }

            let categoryName = components[0]
            let taskName = components[1]

            // Find the category to get habit details
            guard let category = categories.first(where: { $0.name == categoryName }),
                  category.habits.contains(where: { $0.name == taskName }) else { continue }

            // Analyze completion times and patterns
            let completionTimes = completions.compactMap { completion -> Int? in
                // For now, we'll use random times as we don't have actual timestamps
                // In a real implementation, you'd parse actual completion times
                return Int.random(in: 6...22) // Mock completion times between 6 AM and 10 PM
            }

            let completionDays = completions.compactMap { completion -> Int? in
                // Convert date string to day of week
                guard let date = Date.fromDateString(completion.date) else { return nil }
                return Calendar.current.component(.weekday, from: date)
            }

            let averageCompletionTime = completionTimes.isEmpty ? nil : Double(completionTimes.reduce(0, +)) / Double(completionTimes.count)
            let completionRate = Double(completions.filter { $0.isCompleted }.count) / Double(completions.count)

            // Calculate streak (simplified - would need more sophisticated logic)
            let recentCompletions = completions.sorted { $0.date > $1.date }.prefix(7)
            let currentStreak = recentCompletions.prefix(while: { $0.isCompleted }).count

            let pattern = TaskCompletionPattern(
                taskName: taskName,
                categoryName: categoryName,
                completionTimes: completionTimes,
                completionDays: completionDays,
                averageCompletionTime: averageCompletionTime,
                completionRate: completionRate,
                streakLength: currentStreak,
                totalDays: completions.count
            )

            patterns.append(pattern)
        }

        return patterns
    }

    func generateNotificationStrategy(for taskPattern: TaskCompletionPattern, notificationHistory: [NotificationHistory]) -> NotificationStrategy {
        // Analyze notification effectiveness for this task
        let taskNotifications = notificationHistory.filter { $0.taskName == taskPattern.taskName && $0.categoryName == taskPattern.categoryName }
        let tapRate = taskNotifications.isEmpty ? 0.0 : Double(taskNotifications.filter { $0.tapped }.count) / Double(taskNotifications.count)

        // Determine optimal notification time
        var optimalHour: Int
        var confidence: Double
        var urgencyLevel: Int

        if let avgTime = taskPattern.averageCompletionTime {
            // If they usually complete around a certain time, notify 1-2 hours before
            optimalHour = max(6, Int(avgTime) - 1) // Don't notify before 6 AM

            // Higher confidence if we have lots of data
            confidence = min(0.9, Double(taskPattern.totalDays) / 30.0)

            // Urgency based on completion rate and streak
            if taskPattern.completionRate < 0.3 {
                urgencyLevel = 5 // Very urgent - they struggle with this
            } else if taskPattern.streakLength == 0 {
                urgencyLevel = 4 // Urgent - broke their streak
            } else if taskPattern.completionRate > 0.8 {
                urgencyLevel = 2 // Less urgent - they usually do this
            } else {
                urgencyLevel = 3 // Moderate urgency
            }
        } else {
            // No completion data - use category defaults
            optimalHour = getDefaultHourForCategory(taskPattern.categoryName)
            confidence = 0.3 // Low confidence without data
            urgencyLevel = 3 // Moderate urgency
        }

        // Adjust based on notification response rate
        if tapRate < 0.2 {
            // Poor response rate - try different time
            optimalHour = (optimalHour + 2) % 24 // Shift by 2 hours
            confidence *= 0.7 // Reduce confidence
        } else if tapRate > 0.6 {
            // Good response rate - stick with current timing
            confidence *= 1.2 // Increase confidence
        }

        // Generate message template based on task characteristics
        let messageTemplate = generateNotificationTemplate(for: taskPattern, urgencyLevel: urgencyLevel)

        return NotificationStrategy(
            taskName: taskPattern.taskName,
            categoryName: taskPattern.categoryName,
            optimalHour: optimalHour,
            confidence: min(1.0, confidence),
            urgencyLevel: urgencyLevel,
            messageTemplate: messageTemplate,
            lastUpdated: Date()
        )
    }

    private func getDefaultHourForCategory(_ categoryName: String) -> Int {
        switch categoryName.lowercased() {
        case "health": return 8  // Morning for health habits
        case "love": return 19    // Evening for relationship habits
        case "body": return 17    // Afternoon for physical activity
        case "mind": return 7     // Early morning for mental habits
        case "productivity": return 9 // Morning for work habits
        case "relaxation": return 20  // Evening for relaxation
        default: return 9         // Default morning time
        }
    }

    private func generateNotificationTemplate(for taskPattern: TaskCompletionPattern, urgencyLevel: Int) -> String {
        let taskName = taskPattern.taskName.lowercased()

        switch urgencyLevel {
        case 5: // Very urgent - struggling
            return "I know \(taskName) can be challenging, but you've got this! Just a quick reminder to stay on track. 💪"
        case 4: // Urgent - broke streak
            return "Hey there! I noticed you haven't checked off \(taskName) yet. Ready to get back on track? 🌟"
        case 3: // Moderate urgency
            return "Time for your \(taskName) habit! Let's make today count. ✨"
        case 2: // Low urgency - consistent performer
            return "Keeping up the great work! Don't forget your \(taskName) today. 🎯"
        default: // Very low urgency
            return "A gentle reminder for \(taskName) when you have a moment. 🌸"
        }
    }

    func generateSmartNotificationContent(for taskName: String, categoryName: String, strategy: NotificationStrategy, currentStreak: Int, daysWithoutCompletion: Int) -> String {
        var message = strategy.messageTemplate

        // Add streak encouragement if applicable
        if currentStreak > 1 {
            let streakEmojis = ["🔥", "⚡", "🚀", "💫", "🌟"]
            let emoji = streakEmojis[min(currentStreak - 1, streakEmojis.count - 1)]
            message += " You're on a \(currentStreak)-day streak! \(emoji)"
        }

        // Add context based on days without completion
        if daysWithoutCompletion > 0 {
            let encouragementPhrases = [
                "Let's get back to it!",
                "You've got this!",
                "One step at a time!",
                "Small actions matter!",
                "Today is a fresh start!"
            ]
            message += " \(encouragementPhrases.randomElement()!)"
        }

        return message
    }
    
    private func generateCategoryMessage(for categoryName: String) -> String {
        let categoryMessages: [String: [String]] = [
            "Health": [
                "🌟 Outstanding! You've conquered every health goal today!",
                "💪 Your body is thanking you for this incredible dedication!",
                "🎉 Health champion! You've mastered today's wellness journey!",
                "✨ Amazing! You've unlocked the ultimate healthy day!"
            ],
            "Love": [
                "💕 Beautiful! You've spread love in every possible way today!",
                "🌹 Your heart is overflowing with completed acts of love!",
                "💝 Love master! You've touched every corner of connection!",
                "🥰 Incredible! You've made love your superpower today!"
            ],
            "Body": [
                "💪 Phenomenal! Your body is celebrating every achievement!",
                "🏋️ Body goals crushed! You're unstoppable today!",
                "🔥 Amazing! You've honored your body in every way possible!",
                "⚡ Your physical dedication today is truly inspiring!"
            ],
            "Mind": [
                "🧠 Brilliant! Your mind has conquered every challenge today!",
                "📚 Mental mastery achieved! Your brain is thanking you!",
                "🎯 Incredible focus! You've unlocked your mind's full potential!",
                "✨ Mind blown! You've exceeded every mental milestone!"
            ],
            "Productivity": [
                "🚀 Productivity legend! You've accomplished the impossible!",
                "⚡ Unstoppable force! Every task bow before your dedication!",
                "🎯 Mission complete! You've mastered the art of getting things done!",
                "💼 Productivity perfection! You've set the gold standard!"
            ],
            "Relaxation": [
                "🧘 Perfect balance! You've mastered the art of mindful living!",
                "🌸 Serenity achieved! Your soul is dancing with joy!",
                "☮️ Peace master! You've found harmony in every moment!",
                "🌅 Blissful completion! You've embraced tranquility perfectly!"
            ]
        ]
        
        let messages = categoryMessages[categoryName] ?? [
            "🌟 Incredible! You've mastered every aspect of \(categoryName.lowercased()) today!",
            "🎉 Amazing dedication! You've conquered all your \(categoryName.lowercased()) goals!",
            "✨ Outstanding! You've achieved total \(categoryName.lowercased()) mastery!",
            "💫 Phenomenal! You've exceeded every \(categoryName.lowercased()) expectation!"
        ]
        
        return messages.randomElement() ?? "🌟 Amazing! You've achieved total mastery today!"
    }

    private func createHealthDataSummary(healthManager: HealthManager) -> [String: Any] {
        return [
            "steps_today": healthManager.stepCount,
            "sleep_sessions": healthManager.sleepData.count,
            "workouts_count": healthManager.workoutData.count,
            "has_heart_rate_data": !healthManager.heartRateData.isEmpty,
            "total_sleep_hours": calculateTotalSleepHours(sleepData: healthManager.sleepData),
            "last_workout_date": healthManager.workoutData.last?.startDate.description ?? "None"
        ]
    }

    private func calculateTotalSleepHours(sleepData: [HKSample]) -> Double {
        let totalSeconds = sleepData
            .filter { $0.startDate > Calendar.current.date(byAdding: .day, value: -1, to: Date())! }
            .reduce(0) { $0 + $1.endDate.timeIntervalSince($1.startDate) }
        return totalSeconds / 3600.0
    }

    private func simulateAIAnalysis(dataSummary: [String: Any]) {
        // Simulate AI processing delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            let insights = self.generateInsights(from: dataSummary)
            DispatchQueue.main.async {
                self.insights = insights
                self.isAnalyzing = false
            }
        }
    }

    private func generateInsights(from data: [String: Any]) -> [String] {
        var insights: [String] = []

        let steps = data["steps_today"] as? Double ?? 0
        let sleepHours = data["total_sleep_hours"] as? Double ?? 0
        let workoutCount = data["workouts_count"] as? Int ?? 0

        // Step insights
        if steps < 5000 {
            insights.append("You're off to a slow start today. Try taking a 10-minute walk to boost your energy!")
        } else if steps >= 10000 {
            insights.append("Excellent! You've hit your daily step goal. Keep up the great work!")
        } else {
            insights.append("You're making good progress on your steps. Only \(Int(10000 - steps)) more to reach your goal!")
        }

        // Sleep insights
        if sleepHours < 6 {
            insights.append("Your sleep was shorter than ideal. Consider going to bed 30 minutes earlier tonight.")
        } else if sleepHours >= 8 {
            insights.append("Great sleep duration! Quality rest is key to your health goals.")
        } else {
            insights.append("Good sleep duration. Aim for 8 hours consistently for optimal recovery.")
        }

        // Workout insights
        if workoutCount == 0 {
            insights.append("No workouts detected today. How about a quick exercise session? Even 20 minutes helps!")
        } else if workoutCount >= 1 {
            insights.append("Active day! Your workouts are building momentum toward your fitness goals.")
        }

        // Personalized recommendations
        if steps < 7000 && workoutCount == 0 {
            insights.append("Try combining activities: go for a brisk walk while listening to your favorite podcast.")
        }

        if sleepHours < 7 && steps < 8000 {
            insights.append("Low energy day detected. Consider a short power nap and light activity to recharge.")
        }

        return insights
    }

    // Real AI integration would look like this:
    private func callOpenAIAPI(with dataSummary: [String: Any]) async throws -> [String] {
        _ = """
        Analyze this health data and provide 3-4 personalized insights and recommendations:

        \(dataSummary)

        Focus on:
        - Sleep quality and duration patterns
        - Activity levels and exercise consistency
        - Goal progress and motivation
        - Practical, actionable suggestions

        Keep insights encouraging and specific.
        """

        // This would make an actual API call to OpenAI
        // For now, we use the simulated version above
        return []
    }
}
