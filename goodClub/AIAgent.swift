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

    private let openAIKey = ProcessInfo.processInfo.environment["OPENAI_API_KEY"] ?? "ADD_YOUR_OPENAI_KEY_HERE"

    func analyzeHealthData(healthManager: HealthManager) {
        guard !isAnalyzing else { return }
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
