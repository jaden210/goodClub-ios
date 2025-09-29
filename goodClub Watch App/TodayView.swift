//
//  TodayView.swift
//  goodClub Watch App
//
//  Created by AI Assistant on 2025-01-26.
//

import SwiftUI

struct TodayView: View {
    @EnvironmentObject var habitManager: WatchHabitManager
    @State private var currentDate = Date()
    
    var todaysProgress: (completed: Int, total: Int) {
        habitManager.getTodaysProgress()
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                // Header with progress ring
                VStack(spacing: 8) {
                    Text("Today")
                        .font(.title3)
                        .fontWeight(.semibold)
                    
                    // Progress Ring
                    ZStack {
                        Circle()
                            .stroke(Color.gray.opacity(0.3), lineWidth: 6)
                            .frame(width: 70, height: 70)
                        
                        Circle()
                            .trim(from: 0, to: progressPercentage)
                            .stroke(
                                LinearGradient(
                                    colors: [.green, .blue],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                style: StrokeStyle(lineWidth: 6, lineCap: .round)
                            )
                            .frame(width: 70, height: 70)
                            .rotationEffect(.degrees(-90))
                            .animation(.easeInOut(duration: 0.5), value: progressPercentage)
                        
                        VStack(spacing: 1) {
                            Text("\(todaysProgress.completed)")
                                .font(.title3)
                                .fontWeight(.bold)
                            Text("of \(todaysProgress.total)")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.bottom, 4)
                }
                
                // Show loading or content
                if habitManager.categories.isEmpty {
                    VStack(spacing: 8) {
                        Text("Loading habits...")
                            .font(.body)
                            .foregroundColor(.secondary)
                        
                        Button("Refresh") {
                            habitManager.loadData()
                        }
                        .buttonStyle(.bordered)
                    }
                    .padding()
                } else {
                    // Categories with quick tasks
                    LazyVStack(spacing: 6) {
                        ForEach(habitManager.categories) { category in
                            CategoryTodayCard(category: category)
                                .environmentObject(habitManager)
                        }
                    }
                }
            }
            .padding(.horizontal, 4)
        }
        .onAppear {
            currentDate = Date()
            print("TodayView appeared. Categories: \(habitManager.categories.count)")
        }
    }
    
    private var progressPercentage: Double {
        guard todaysProgress.total > 0 else { return 0 }
        return Double(todaysProgress.completed) / Double(todaysProgress.total)
    }
}

struct CategoryTodayCard: View {
    @EnvironmentObject var habitManager: WatchHabitManager
    let category: WatchHabitCategory
    
    private var enabledHabits: [WatchHabit] {
        category.habits.filter { $0.isEnabled }
    }
    
    private var categoryProgress: (completed: Int, target: Int) {
        habitManager.getCategoryProgress(for: category.name, date: Date())
    }
    
    var body: some View {
        VStack(spacing: 8) {
            // Category Header
            HStack {
                Image(systemName: category.icon)
                    .foregroundColor(category.color)
                    .font(.system(size: 16, weight: .medium))
                
                Text(category.name)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.primary)
                
                Spacer()
                
                Text("\(categoryProgress.completed)/\(categoryProgress.target)")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)
            }
            
            // Quick habit toggles (show first 3 enabled habits)
            VStack(spacing: 4) {
                ForEach(Array(enabledHabits.prefix(3))) { habit in
                    HabitQuickToggle(habit: habit, category: category)
                }
                
                if enabledHabits.count > 3 {
                    NavigationLink(destination: CategoryDetailView(category: category)) {
                        HStack {
                            Image(systemName: "ellipsis")
                                .foregroundColor(.secondary)
                            Text("View All (\(enabledHabits.count))")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                            Spacer()
                        }
                        .padding(.vertical, 4)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
        .padding(8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(category.color.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(category.color.opacity(0.3), lineWidth: 1)
                )
        )
    }
}

struct HabitQuickToggle: View {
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
            HStack(spacing: 8) {
                Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(isCompleted ? .green : .secondary)
                    .font(.system(size: 16, weight: .medium))
                
                Text(habit.name)
                    .font(.system(size: 12))
                    .foregroundColor(.primary)
                    .lineLimit(1)
                    .multilineTextAlignment(.leading)
                
                Spacer(minLength: 0)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
        .animation(.easeInOut(duration: 0.2), value: isCompleted)
    }
}

#Preview {
    TodayView()
        .environmentObject(WatchHabitManager())
}
