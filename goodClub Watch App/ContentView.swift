//
//  ContentView.swift
//  goodClub Watch App
//
//  Created by AI Assistant on 2025-01-26.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var habitManager: WatchHabitManager
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Today's Tasks
            TodayView()
                .environmentObject(habitManager)
                .tag(0)
            
            // Categories Overview
            CategoriesView()
                .environmentObject(habitManager)
                .tag(1)
            
            // Weekly Progress
            WeeklyProgressView()
                .environmentObject(habitManager)
                .tag(2)
            
            // Debug View (temporary)
            DebugView()
                .environmentObject(habitManager)
                .tag(3)
        }
        .tabViewStyle(PageTabViewStyle())
        .indexViewStyle(PageIndexViewStyle(backgroundDisplayMode: .always))
        .onAppear {
            print("ContentView appeared, loading data...")
            habitManager.loadData()
            print("Categories loaded: \(habitManager.categories.count)")
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(WatchHabitManager())
}
