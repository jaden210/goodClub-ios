//
//  DebugView.swift
//  goodClub Watch App
//
//  Created by AI Assistant on 2025-01-26.
//

import SwiftUI

struct DebugView: View {
    @EnvironmentObject var habitManager: WatchHabitManager
    @State private var debugInfo = ""
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                Text("Watch Debug")
                    .font(.title3)
                    .fontWeight(.bold)
                
                Text("Categories: \(habitManager.categories.count)")
                    .font(.body)
                
                Text("Completions: \(habitManager.taskCompletions.count)")
                    .font(.body)
                
                if !habitManager.categories.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Categories:")
                            .font(.caption)
                            .fontWeight(.medium)
                        
                        ForEach(habitManager.categories.prefix(3)) { category in
                            Text("• \(category.name) (\(category.habits.count) habits)")
                                .font(.caption2)
                        }
                    }
                }
                
                Button("Reload Data") {
                    habitManager.loadData()
                }
                .buttonStyle(.bordered)
                
                Button("Test Data") {
                    debugInfo = checkSharedDefaults()
                }
                .buttonStyle(.bordered)
                
                if !debugInfo.isEmpty {
                    Text(debugInfo)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal, 8)
        }
    }
    
    private func checkSharedDefaults() -> String {
        guard let sharedDefaults = UserDefaults(suiteName: "group.com.goodclub.shared") else {
            return "No shared defaults available"
        }
        
        let categoriesData = sharedDefaults.data(forKey: "habit_categories")
        let completionsData = sharedDefaults.data(forKey: "task_completions")
        
        var info = ""
        if let categoriesData = categoriesData {
            info += "Categories data: \(categoriesData.count) bytes\n"
        } else {
            info += "No categories data\n"
        }
        
        if let completionsData = completionsData {
            info += "Completions data: \(completionsData.count) bytes\n"
        } else {
            info += "No completions data\n"
        }
        
        return info
    }
}

#Preview {
    DebugView()
        .environmentObject(WatchHabitManager())
}

