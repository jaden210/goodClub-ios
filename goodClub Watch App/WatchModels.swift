//
//  WatchModels.swift
//  goodClub Watch App
//
//  Created by AI Assistant on 2025-01-26.
//

import Foundation
import SwiftUI

// MARK: - Watch-specific models that mirror the main app

struct WatchHabitCategory: Identifiable, Codable {
    let id: UUID
    let name: String
    let colorHex: String
    let icon: String
    let targetCount: Int
    let habits: [WatchHabit]
    let isCustom: Bool
    
    var color: Color {
        Color(hex: colorHex)
    }
    
    enum CodingKeys: String, CodingKey {
        case id, name, colorName, icon, targetCount, habits, isCustom
    }
    
    init(id: UUID, name: String, colorHex: String, icon: String, targetCount: Int, habits: [WatchHabit], isCustom: Bool = false) {
        self.id = id
        self.name = name
        self.colorHex = colorHex
        self.icon = icon
        self.targetCount = targetCount
        self.habits = habits
        self.isCustom = isCustom
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = (try? container.decode(UUID.self, forKey: .id)) ?? UUID()
        self.name = try container.decode(String.self, forKey: .name)
        
        // Decode color from name (with fallback for old data)
        let colorName = try container.decodeIfPresent(String.self, forKey: .colorName) ?? colorNameFromCategoryName(name)
        self.colorHex = colorHexFromName(colorName)
        
        self.icon = try container.decode(String.self, forKey: .icon)
        self.targetCount = try container.decode(Int.self, forKey: .targetCount)
        self.habits = try container.decode([WatchHabit].self, forKey: .habits)
        self.isCustom = try container.decodeIfPresent(Bool.self, forKey: .isCustom) ?? false
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(nameForColor(colorHex), forKey: .colorName)
        try container.encode(icon, forKey: .icon)
        try container.encode(targetCount, forKey: .targetCount)
        try container.encode(habits, forKey: .habits)
        try container.encode(isCustom, forKey: .isCustom)
    }
    
    private func nameForColor(_ colorHex: String) -> String {
        switch colorHex {
        case "10B981": return "health"
        case "EC4899": return "love"
        case "3B82F6": return "body"
        case "8B5CF6": return "mind"
        case "F97316": return "productivity"
        case "06B6D4": return "relaxation"
        default: return "health"
        }
    }
    
    private func colorNameFromCategoryName(_ categoryName: String) -> String {
        switch categoryName.lowercased() {
        case "health": return "health"
        case "love": return "love"
        case "body": return "body"
        case "mind": return "mind"
        case "productivity": return "productivity"
        case "relaxation": return "relaxation"
        default: return "health"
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
}

struct WatchHabit: Identifiable, Codable {
    let id: UUID
    let name: String
    let description: String
    let isCustom: Bool
    var isEnabled: Bool
    
    enum CodingKeys: String, CodingKey {
        case id, name, description, isCustom, isEnabled
    }
    
    init(id: UUID, name: String, description: String, isCustom: Bool = false, isEnabled: Bool = true) {
        self.id = id
        self.name = name
        self.description = description
        self.isCustom = isCustom
        self.isEnabled = isEnabled
    }
}

struct WatchTaskCompletion: Codable {
    let taskName: String
    let categoryName: String
    let date: String
    let isCompleted: Bool
}

// MARK: - Color extension for watch
extension Color {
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
}
