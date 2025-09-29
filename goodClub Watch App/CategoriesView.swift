//
//  CategoriesView.swift
//  goodClub Watch App
//
//  Created by AI Assistant on 2025-01-26.
//

import SwiftUI

struct CategoriesView: View {
    @EnvironmentObject var habitManager: WatchHabitManager
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 8) {
                    ForEach(habitManager.categories) { category in
                        NavigationLink(destination: CategoryDetailView(category: category)) {
                            CategoryCard(category: category)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.horizontal, 8)
            }
            .navigationTitle("Categories")
        }
    }
}

struct CategoryCard: View {
    @EnvironmentObject var habitManager: WatchHabitManager
    let category: WatchHabitCategory
    
    private var categoryProgress: (completed: Int, target: Int) {
        habitManager.getCategoryProgress(for: category.name, date: Date())
    }
    
    private var progressPercentage: Double {
        guard categoryProgress.target > 0 else { return 0 }
        return Double(categoryProgress.completed) / Double(categoryProgress.target)
    }
    
    private var enabledHabitsCount: Int {
        category.habits.filter { $0.isEnabled }.count
    }
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                // Icon and title
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Image(systemName: category.icon)
                            .foregroundColor(category.color)
                            .font(.system(size: 20, weight: .medium))
                        
                        Text(category.name)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primary)
                    }
                    
                    Text("\(enabledHabitsCount) tasks")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Progress indicator
                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(categoryProgress.completed)/\(categoryProgress.target)")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.primary)
                    
                    Text("\(Int(progressPercentage * 100))%")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
            }
            
            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 4)
                        .cornerRadius(2)
                    
                    Rectangle()
                        .fill(category.color)
                        .frame(width: geometry.size.width * progressPercentage, height: 4)
                        .cornerRadius(2)
                        .animation(.easeInOut(duration: 0.3), value: progressPercentage)
                }
            }
            .frame(height: 4)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(category.color.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(category.color.opacity(0.2), lineWidth: 1)
                )
        )
    }
}

#Preview {
    CategoriesView()
        .environmentObject(WatchHabitManager())
}

