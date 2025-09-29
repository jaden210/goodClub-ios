//
//  CategoryDetailView.swift
//  goodClub Watch App
//
//  Created by AI Assistant on 2025-01-26.
//

import SwiftUI

struct CategoryDetailView: View {
    @EnvironmentObject var habitManager: WatchHabitManager
    let category: WatchHabitCategory
    
    private var enabledHabits: [WatchHabit] {
        category.habits.filter { $0.isEnabled }
    }
    
    private var categoryProgress: (completed: Int, target: Int) {
        habitManager.getCategoryProgress(for: category.name, date: Date())
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                // Header with progress
                VStack(spacing: 8) {
                    HStack {
                        Image(systemName: category.icon)
                            .foregroundColor(category.color)
                            .font(.system(size: 24, weight: .medium))
                        
                        Text(category.name)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.primary)
                    }
                    
                    Text("Goal: \(categoryProgress.completed) of \(categoryProgress.target) completed")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                    
                    // Progress bar
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            Rectangle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(height: 6)
                                .cornerRadius(3)
                            
                            Rectangle()
                                .fill(category.color)
                                .frame(width: geometry.size.width * progressPercentage, height: 6)
                                .cornerRadius(3)
                                .animation(.easeInOut(duration: 0.3), value: progressPercentage)
                        }
                    }
                    .frame(height: 6)
                }
                .padding(.bottom, 8)
                
                // Habits list
                LazyVStack(spacing: 6) {
                    ForEach(enabledHabits) { habit in
                        HabitDetailRow(habit: habit, category: category)
                    }
                }
            }
            .padding(.horizontal, 8)
        }
        .navigationTitle(category.name)
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var progressPercentage: Double {
        guard categoryProgress.target > 0 else { return 0 }
        return Double(categoryProgress.completed) / Double(categoryProgress.target)
    }
}

struct HabitDetailRow: View {
    @EnvironmentObject var habitManager: WatchHabitManager
    let habit: WatchHabit
    let category: WatchHabitCategory
    
    private var isCompleted: Bool {
        habitManager.isHabitCompleted(habitId: habit.id, date: Date())
    }
    
    var body: some View {
        Button(action: {
            habitManager.toggleHabitCompletion(habitId: habit.id, date: Date())
        }) {
            HStack(spacing: 10) {
                // Completion indicator
                Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(isCompleted ? .green : .secondary)
                    .font(.system(size: 18, weight: .medium))
                
                // Habit info
                VStack(alignment: .leading, spacing: 2) {
                    Text(habit.name)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.primary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    
                    if !habit.description.isEmpty {
                        Text(habit.description)
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                            .multilineTextAlignment(.leading)
                    }
                }
                
                Spacer(minLength: 0)
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 10)
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(isCompleted ? category.color.opacity(0.1) : Color.clear)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(
                            isCompleted ? category.color.opacity(0.3) : Color.gray.opacity(0.2),
                            lineWidth: 1
                        )
                )
        )
        .animation(.easeInOut(duration: 0.2), value: isCompleted)
    }
}

#Preview {
    let sampleCategory = WatchHabitCategory(
        id: UUID(),
        name: "Health",
        colorHex: "10B981",
        icon: "apple.logo",
        targetCount: 4,
        habits: [
            WatchHabit(
                id: UUID(),
                name: "Drink water",
                description: "Stay hydrated",
                isCustom: false,
                isEnabled: true
            )
        ]
    )
    
    CategoryDetailView(category: sampleCategory)
        .environmentObject(WatchHabitManager())
}

