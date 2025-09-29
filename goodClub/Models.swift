//
//  Models.swift
//  GoodClub
//
//  Created by AI Assistant on 2025-01-24.
//

import Foundation
import SwiftUI

// MARK: - Habit Models

struct HabitCategory: Identifiable, Codable, Equatable {
    let id = UUID()
    let name: String
    let color: Color
    let icon: String
    let targetCount: Int
    let habits: [Habit]
    let isCustom: Bool

    enum CodingKeys: String, CodingKey {
        case id, name, colorName, icon, targetCount, habits, isCustom
    }

    init(name: String, color: Color, icon: String, targetCount: Int, habits: [Habit], isCustom: Bool = false) {
        self.name = name
        self.color = color
        self.icon = icon
        self.targetCount = targetCount
        self.habits = habits
        self.isCustom = isCustom
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.name = try container.decode(String.self, forKey: .name)

        // Decode color from name (with fallback for old data)
        let colorName = try container.decodeIfPresent(String.self, forKey: .colorName) ?? HabitCategory.colorNameFromCategoryName(name)
        self.color = HabitCategory.colorFromName(colorName)

        self.icon = try container.decode(String.self, forKey: .icon)
        self.targetCount = try container.decode(Int.self, forKey: .targetCount)
        self.habits = try container.decode([Habit].self, forKey: .habits)
        self.isCustom = try container.decodeIfPresent(Bool.self, forKey: .isCustom) ?? false
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(name, forKey: .name)
        try container.encode(nameForColor(color), forKey: .colorName)
        try container.encode(icon, forKey: .icon)
        try container.encode(targetCount, forKey: .targetCount)
        try container.encode(habits, forKey: .habits)
        try container.encode(isCustom, forKey: .isCustom)
    }

    private func nameForColor(_ color: Color) -> String {
        // This is a simple approach - we'll match colors by their usage in default categories
        // In a more robust implementation, you might want to store actual color values
        switch color {
        case Color.healthGreen, Color(hex: "10B981"): return "health"
        case Color.loveRed, Color(hex: "EC4899"): return "love"
        case Color.bodyBlue, Color(hex: "3B82F6"): return "body"
        case Color.mindPurple, Color(hex: "8B5CF6"): return "mind"
        case Color.productivityOrange, Color(hex: "F97316"): return "productivity"
        case Color.relaxationCyan, Color(hex: "06B6D4"): return "relaxation"
        default: return "health" // Default fallback
        }
    }

    private static func colorNameFromCategoryName(_ categoryName: String) -> String {
        switch categoryName.lowercased() {
        case "health": return "health"
        case "love": return "love"
        case "body": return "body"
        case "mind": return "mind"
        case "productivity": return "productivity"
        case "relaxation": return "relaxation"
        default: return "health" // Default fallback
        }
    }

    private static func colorFromName(_ name: String) -> Color {
        switch name {
        case "health": return Color.healthGreen
        case "love": return Color.loveRed
        case "body": return Color.bodyBlue
        case "mind": return Color.mindPurple
        case "productivity": return Color.productivityOrange
        case "relaxation": return Color.relaxationCyan
        default: return Color.healthGreen
        }
    }

    static func == (lhs: HabitCategory, rhs: HabitCategory) -> Bool {
        lhs.id == rhs.id
    }
}

struct Habit: Identifiable, Codable {
    let id = UUID()
    let name: String
    let description: String
    let isCustom: Bool
    var isEnabled: Bool
    
    enum CodingKeys: String, CodingKey {
        case id, name, description, isCustom, isEnabled
    }
    
    init(name: String, description: String, isCustom: Bool = false, isEnabled: Bool = true) {
        self.name = name
        self.description = description
        self.isCustom = isCustom
        self.isEnabled = isEnabled
    }
}

// MARK: - New Simple Completion System

struct TaskCompletion: Codable {
    let taskName: String
    let categoryName: String
    let date: String // Store as YYYY-MM-DD string for easy querying
    let isCompleted: Bool
}

// MARK: - Legacy Model (keeping for migration)

struct HabitCompletion: Identifiable, Codable {
    let id = UUID()
    let habitId: UUID
    let date: Date
    let isCompleted: Bool
    
    enum CodingKeys: String, CodingKey {
        case id, habitId, date, isCompleted
    }
}

struct Reward: Identifiable, Codable {
    let id = UUID()
    let name: String
    let categoryName: String
    let iconName: String

    enum CodingKeys: String, CodingKey {
        case id, name, categoryName, iconName
    }
}

struct EarnedReward: Identifiable, Codable {
    let id = UUID()
    let rewardId: UUID
    let name: String
    let categoryName: String
    let iconName: String
    let earnedDate: Date
    var redeemedDate: Date?
    var notes: String?

    var isRedeemed: Bool {
        redeemedDate != nil
    }

    enum CodingKeys: String, CodingKey {
        case id, rewardId, name, categoryName, iconName, earnedDate, redeemedDate, notes
    }
}

struct CheatReward: Identifiable, Codable, Equatable {
    let id = UUID()
    let name: String
    let description: String
    let iconName: String
    let category: String
    var isEnabled: Bool

    enum CodingKeys: String, CodingKey {
        case id, name, description, iconName, category, isEnabled
    }

    static func == (lhs: CheatReward, rhs: CheatReward) -> Bool {
        lhs.id == rhs.id
    }
}

struct RewardSettings: Codable {
    var isEnabled: Bool = false
    var enabledCheatRewards: [CheatReward] = []
    var disabledCheatRewards: [CheatReward] = []

    enum CodingKeys: String, CodingKey {
        case isEnabled, enabledCheatRewards, disabledCheatRewards
    }
}

struct WeeklyRewardProgress: Codable {
    let weekStartDate: Date
    var halfProgressRewardEarned: Bool = false
    var fullProgressRewardEarned: Bool = false
    var totalWeeklyTasksCompleted: Int = 0

    enum CodingKeys: String, CodingKey {
        case weekStartDate, halfProgressRewardEarned, fullProgressRewardEarned, totalWeeklyTasksCompleted
    }
}

struct DailyProgress: Codable {
    let date: Date
    let categoryProgress: [String: Int] // categoryName: completedCount
    let earnedRewards: [EarnedReward]
}

// MARK: - Widget Models

struct WidgetCategory: Codable, Identifiable {
    let id: UUID
    let name: String
    let colorHex: String
    let iconName: String
    let completedCount: Int
    let targetCount: Int
    let percentage: Double

    var color: Color {
        Color(hex: colorHex)
    }
}

// MARK: - AI Notification Models

struct NotificationHistory: Codable {
    let id = UUID()
    let notificationId: String
    let taskName: String?
    let categoryName: String?
    let scheduledDate: Date
    let sentDate: Date?
    var tapped: Bool
    var dismissed: Bool
    let messageContent: String

    enum CodingKeys: String, CodingKey {
        case id, notificationId, taskName, categoryName, scheduledDate, sentDate, tapped, dismissed, messageContent
    }
}

struct TaskCompletionPattern: Codable {
    let taskName: String
    let categoryName: String
    let completionTimes: [Int] // Hour of day (0-23) when task was completed
    let completionDays: [Int] // Day of week (1-7, Sunday=1) when task was completed
    let averageCompletionTime: Double? // Average hour of completion
    let completionRate: Double // Percentage of days task is completed
    let streakLength: Int // Current completion streak
    let totalDays: Int // Total days tracked
}

struct NotificationStrategy: Codable {
    let taskName: String
    let categoryName: String
    let optimalHour: Int // Best hour to send notification
    let confidence: Double // How confident we are in this timing (0-1)
    let urgencyLevel: Int // 1-5, how urgently to remind
    let messageTemplate: String // Template for notification content
    let lastUpdated: Date
}

// MARK: - Extensions

extension Date {
    func toDateString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: self)
    }
    
    static func fromDateString(_ dateString: String) -> Date? {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.date(from: dateString)
    }
}

extension Color {
    // Initialize Color from hex string
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }

    // MARK: - Category Colors
    static let healthGreen = Color(hex: "10B981")      // Emerald
    static let loveRed = Color(hex: "EC4899")           // Pink
    static let bodyBlue = Color(hex: "3B82F6")          // Blue
    static let mindPurple = Color(hex: "8B5CF6")        // Violet
    static let productivityOrange = Color(hex: "F97316") // Orange
    static let relaxationCyan = Color(hex: "06B6D4")    // Cyan

    // MARK: - Category Variants (for different states)
    static let healthGreenLight = Color(hex: "34D399")  // Light emerald
    static let healthGreenDark = Color(hex: "059669")   // Dark emerald
    static let loveRedLight = Color(hex: "F472B6")       // Light pink
    static let loveRedDark = Color(hex: "DB2777")       // Dark pink
    static let bodyBlueLight = Color(hex: "60A5FA")     // Light blue
    static let bodyBlueDark = Color(hex: "2563EB")      // Dark blue
    static let mindPurpleLight = Color(hex: "A78BFA")   // Light violet
    static let mindPurpleDark = Color(hex: "7C3AED")    // Dark violet
    static let productivityOrangeLight = Color(hex: "FB923C") // Light orange
    static let productivityOrangeDark = Color(hex: "EA580C")   // Dark orange
    static let relaxationCyanLight = Color(hex: "22D3EE")     // Light cyan
    static let relaxationCyanDark = Color(hex: "0891B2")      // Dark cyan

    // MARK: - Semantic Colors
    static let success = Color(hex: "10B981")           // Emerald for success states
    static let warning = Color(hex: "F59E0B")           // Amber for warnings
    static let error = Color(hex: "EF4444")             // Red for errors
    static let info = Color(hex: "3B82F6")              // Blue for info states

    // MARK: - UI Colors
    static let primaryBackground = Color(hex: "FFFFFF") // Pure white for main backgrounds
    static let secondaryBackground = Color(hex: "F8FAFC") // Very light gray-blue
    static let tertiaryBackground = Color(hex: "F1F5F9")  // Light gray for cards

    static let primaryText = Color(hex: "1E293B")       // Dark slate for primary text
    static let secondaryText = Color(hex: "64748B")     // Medium gray for secondary text
    static let tertiaryText = Color(hex: "94A3B8")      // Light gray for tertiary text

    static let border = Color(hex: "E2E8F0")            // Very light gray for borders
    static let separator = Color(hex: "F1F5F9")         // Light gray for separators

    // MARK: - Interactive Colors
    static let accentPrimary = Color(hex: "3B82F6")     // Blue for primary actions
    static let accentSecondary = Color(hex: "6366F1")   // Indigo for secondary actions
    static let accentSuccess = Color(hex: "10B981")     // Emerald for success actions

    // MARK: - Status Colors
    static let completed = Color(hex: "10B981")         // Green for completed tasks
    static let pending = Color(hex: "F59E0B")           // Amber for pending tasks
    static let missed = Color(hex: "EF4444")            // Red for missed tasks

    // MARK: - Glass Effect Compatible Colors
    static let glassBackground = Color.white.opacity(0.8)
    static let glassBorder = Color.white.opacity(0.2)
    static let glassShadow = Color.black.opacity(0.1)

    // MARK: - Gradient Colors for Special Effects
    static let premiumGradientStart = Color(hex: "667EEA") // Purple-blue gradient
    static let premiumGradientEnd = Color(hex: "764BA2")   // Dark purple

    static let sunriseGradientStart = Color(hex: "FF9A9E") // Pink-orange sunrise
    static let sunriseGradientMiddle = Color(hex: "FECFEF") // Light pink
    static let sunriseGradientEnd = Color(hex: "FFECD2")   // Cream

    static let sunsetGradientStart = Color(hex: "667EEA")  // Blue-purple sunset
    static let sunsetGradientMiddle = Color(hex: "764BA2") // Purple
    static let sunsetGradientEnd = Color(hex: "F093FB")    // Pink

    // Dynamic background colors based on day of week
    static func backgroundGradient(for weekday: Int) -> [Color] {
        switch weekday {
        case 1: // Sunday - Restful blue
            return [Color.blue.opacity(0.3), Color.cyan.opacity(0.2), Color.teal.opacity(0.3)]
        case 2: // Monday - Energetic orange
            return [Color.orange.opacity(0.4), Color.red.opacity(0.2), Color.yellow.opacity(0.3)]
        case 3: // Tuesday - Fresh green
            return [Color.green.opacity(0.3), Color.mint.opacity(0.2), Color.teal.opacity(0.2)]
        case 4: // Wednesday - Balanced purple
            return [Color.purple.opacity(0.3), Color.indigo.opacity(0.2), Color.blue.opacity(0.2)]
        case 5: // Thursday - Creative pink
            return [Color.pink.opacity(0.3), Color.purple.opacity(0.2), Color.red.opacity(0.2)]
        case 6: // Friday - Social yellow
            return [Color.yellow.opacity(0.3), Color.orange.opacity(0.2), Color.red.opacity(0.2)]
        case 7: // Saturday - Relaxed cyan
            return [Color.cyan.opacity(0.3), Color.blue.opacity(0.2), Color.teal.opacity(0.2)]
        default:
            return [Color.gray.opacity(0.2), Color.blue.opacity(0.2)]
        }
    }
}

extension Date {
    func weekday() -> Int {
        Calendar.current.component(.weekday, from: self)
    }

    func startOfWeek() -> Date {
        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: self)
        let mondayOffset = weekday == 1 ? -6 : -(weekday - 2)
        return calendar.date(byAdding: .day, value: mondayOffset, to: self)!
    }

    func formattedDayAndDate() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d"
        return formatter.string(from: self)
    }

    func shortWeekdayName() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        return formatter.string(from: self)
    }
}

