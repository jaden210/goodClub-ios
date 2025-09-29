//
//  WeeklyProgressView.swift
//  goodClub Watch App
//
//  Created by AI Assistant on 2025-01-26.
//

import SwiftUI

struct WeeklyProgressView: View {
    @EnvironmentObject var habitManager: WatchHabitManager
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 12) {
                    // Weekly overview
                    WeeklyOverviewCard()
                    
                    // Category breakdown
                    VStack(spacing: 8) {
                        HStack {
                            Text("Categories")
                                .font(.system(size: 14, weight: .semibold))
                            Spacer()
                        }
                        
                        LazyVStack(spacing: 6) {
                            ForEach(habitManager.categories) { category in
                                CategoryWeeklyCard(category: category)
                            }
                        }
                    }
                }
                .padding(.horizontal, 8)
            }
            .navigationTitle("Progress")
        }
    }
}

struct WeeklyOverviewCard: View {
    @EnvironmentObject var habitManager: WatchHabitManager
    
    private var weeklyStats: (totalTasks: Int, completedTasks: Int, percentage: Double) {
        let calendar = Calendar.current
        let now = Date()
        let startOfWeek = now.startOfWeek()
        
        var totalPossible = 0
        var totalCompleted = 0
        
        for dayOffset in 0..<7 {
            if let date = calendar.date(byAdding: .day, value: dayOffset, to: startOfWeek) {
                for category in habitManager.categories {
                    let enabledCount = category.habits.filter { $0.isEnabled }.count
                    totalPossible += min(enabledCount, category.targetCount)
                    totalCompleted += habitManager.getCompletedHabitsCount(categoryName: category.name, date: date)
                }
            }
        }
        
        let percentage = totalPossible > 0 ? Double(totalCompleted) / Double(totalPossible) * 100 : 0
        return (totalPossible, totalCompleted, percentage)
    }
    
    var body: some View {
        VStack(spacing: 8) {
            Text("This Week")
                .font(.system(size: 14, weight: .semibold))
            
            // Progress ring
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.2), lineWidth: 6)
                    .frame(width: 60, height: 60)
                
                Circle()
                    .trim(from: 0, to: weeklyStats.percentage / 100)
                    .stroke(
                        LinearGradient(
                            colors: [.blue, .green],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        style: StrokeStyle(lineWidth: 6, lineCap: .round)
                    )
                    .frame(width: 60, height: 60)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 0.5), value: weeklyStats.percentage)
                
                Text("\(Int(weeklyStats.percentage))%")
                    .font(.system(size: 12, weight: .bold))
            }
            
            VStack(spacing: 2) {
                Text("\(weeklyStats.completedTasks) of \(weeklyStats.totalTasks)")
                    .font(.system(size: 13, weight: .medium))
                
                Text("tasks completed")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.blue.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.blue.opacity(0.2), lineWidth: 1)
                )
        )
    }
}

struct CategoryWeeklyCard: View {
    @EnvironmentObject var habitManager: WatchHabitManager
    let category: WatchHabitCategory
    
    private var weeklyProgress: Int {
        let calendar = Calendar.current
        let now = Date()
        let startOfWeek = now.startOfWeek()
        
        var totalCompleted = 0
        for dayOffset in 0..<7 {
            if let date = calendar.date(byAdding: .day, value: dayOffset, to: startOfWeek) {
                totalCompleted += habitManager.getCompletedHabitsCount(categoryName: category.name, date: date)
            }
        }
        return totalCompleted
    }
    
    private var weeklyTarget: Int {
        return category.targetCount * 7
    }
    
    private var progressPercentage: Double {
        guard weeklyTarget > 0 else { return 0 }
        return Double(weeklyProgress) / Double(weeklyTarget)
    }
    
    var body: some View {
        HStack(spacing: 10) {
            // Icon
            Image(systemName: category.icon)
                .foregroundColor(category.color)
                .font(.system(size: 16, weight: .medium))
                .frame(width: 20, height: 20)
            
            // Category info
            VStack(alignment: .leading, spacing: 2) {
                Text(category.name)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.primary)
                
                Text("\(weeklyProgress)/\(weeklyTarget)")
                    .font(.system(size: 10))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Progress indicator
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(Int(progressPercentage * 100))%")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.primary)
                
                // Mini progress bar
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        Rectangle()
                            .fill(Color.gray.opacity(0.2))
                            .frame(height: 3)
                            .cornerRadius(1.5)
                        
                        Rectangle()
                            .fill(category.color)
                            .frame(width: geometry.size.width * progressPercentage, height: 3)
                            .cornerRadius(1.5)
                            .animation(.easeInOut(duration: 0.3), value: progressPercentage)
                    }
                }
                .frame(width: 40, height: 3)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(category.color.opacity(0.05))
        )
    }
}

// Extension for week calculation
extension Date {
    func startOfWeek() -> Date {
        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: self)
        let mondayOffset = weekday == 1 ? -6 : -(weekday - 2)
        return calendar.date(byAdding: .day, value: mondayOffset, to: self)!
    }
}

#Preview {
    WeeklyProgressView()
        .environmentObject(WatchHabitManager())
}

