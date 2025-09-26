//
//  DailyHabitsView.swift
//  GoodClub
//
//  Created by AI Assistant on 2025-01-24.
//

import SwiftUI

struct DailyHabitsView: View {
    @EnvironmentObject var habitManager: HabitManager
    @Binding var selectedDate: Date
    @State private var showingRewardPopup = false
    @State private var earnedReward: EarnedReward?
    @State private var refreshTrigger = UUID()
    @State private var isConfettiActive = false
    @State private var confettiColor: Color = .blue

    private var currentDateString: String {
        selectedDate.formattedDayAndDate()
    }

    private var isToday: Bool {
        Calendar.current.isDateInToday(selectedDate)
    }

    var body: some View {
        ZStack {
            DynamicBackgroundView()

            VStack(spacing: 0) {
                // Scrollable content
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        // Main content
                        VStack(spacing: 20) {
                            if habitManager.categories.isEmpty {
                                VStack(spacing: 16) {
                                    Image(systemName: "gear")
                                        .font(.system(size: 48, weight: .light))
                                        .foregroundColor(.secondary)
                                    
                                    Text("No Active Categories")
                                        .font(.system(size: 24, weight: .semibold, design: .rounded))
                                        .foregroundColor(.primary)
                                    
                                    Text("Tap the settings gear above to choose categories and habits for your Good Club journey")
                                        .font(.system(size: 16, design: .rounded))
                                        .foregroundColor(.secondary)
                                        .multilineTextAlignment(.center)
                                        .padding(.horizontal, 20)
                                    
                                    NavigationLink(destination: OnboardingView(isSettingsMode: true)) {
                                        Text("Get Started")
                                            .font(.headline)
                                            .fontWeight(.semibold)
                                            .frame(maxWidth: .infinity)
                                            .padding()
                                    }
                                    .buttonStyle(.glassProminent)
                                    .padding(.horizontal, 40)
                                    .padding(.top, 16)
                                }
                                .padding(.vertical, 60)
                            } else {
                                ForEach(habitManager.categories) { category in
                                    let completedCount = habitManager.getCompletedHabitsCount(
                                        categoryName: category.name,
                                        date: selectedDate
                                    )

                                    CategoryCardView(
                                        category: category,
                                        completedCount: completedCount,
                                        date: selectedDate,
                                        habitManager: habitManager,
                                        onToggleHabit: { habitId in
                                            habitManager.toggleHabitCompletion(habitId: habitId, date: selectedDate)

                                            // Check if reward was earned after toggle
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                                checkForNewRewards()
                                            }
                                        },
                                        onLongPressHabit: { habitId in
                                            // Handle notes - for now just haptic feedback
                                            let generator = UIImpactFeedbackGenerator(style: .medium)
                                            generator.impactOccurred()
                                        },
                                        onGoalCompleted: handleGoalCompleted,
                                        isReadOnly: habitManager.isDateReadOnly(selectedDate)
                                    )
                                    .id("\(category.id)-\(category.targetCount)-\(refreshTrigger.uuidString)")
                                }
                            }
                        }
                        .padding(.vertical, 20)
                        .padding(.bottom, 20) // Reduced space since using native tab bar
                    }
                }
            }
        }
        .overlay(
            Group {
                if showingRewardPopup, let reward = earnedReward {
                    RewardPopupView(reward: reward, isPresented: $showingRewardPopup)
                        .transition(.scale.combined(with: .opacity))
                }
            }
        )
        .overlay(
            ConfettiView(categoryColor: confettiColor, isActive: isConfettiActive)
        )
        .onAppear {
            // Force refresh when view appears (including after returning from settings)
            refreshTrigger = UUID()
        }
        .onChange(of: habitManager.categories) { oldValue, newValue in
            // Force refresh when categories change (e.g., after returning from settings)
            refreshTrigger = UUID()
        }
        .onReceive(NotificationCenter.default.publisher(for: .categoriesUpdated)) { _ in
            // Force refresh when categories are updated from settings
            refreshTrigger = UUID()
        }
        .navigationTitle(currentDateString)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            // Calendar button for date picking
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink(destination: DatePickerView(selectedDate: $selectedDate)) {
                    Image(systemName: "calendar")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.secondary)
                }
            }

            // Settings button for category customization
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink(destination: OnboardingView(isSettingsMode: true)) {
                    Image(systemName: "gear")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.secondary)
                }
            }
        }
    }


    private func checkForNewRewards() {
        // Check if any new rewards were earned
        let today = Calendar.current.startOfDay(for: Date())
        for category in habitManager.categories {
            let completedCount = habitManager.getCompletedHabitsCount(categoryName: category.name, date: today)

            if completedCount >= category.targetCount,
               let rewardIndex = habitManager.categories.firstIndex(where: { $0.name == category.name }),
               rewardIndex < habitManager.availableRewards.count {

                let reward = habitManager.availableRewards[rewardIndex]

                // Check if this reward was earned in the last action
                let recentlyEarned = habitManager.earnedRewards.contains { earnedReward in
                    earnedReward.rewardId == reward.id &&
                    Calendar.current.isDate(earnedReward.earnedDate, equalTo: Date(), toGranularity: .minute)
                }

                if recentlyEarned, let earnedReward = habitManager.earnedRewards.last(where: { $0.rewardId == reward.id }) {
                    self.earnedReward = earnedReward
                    showingRewardPopup = true
                    break
                }
            }
        }
    }

    private func handleGoalCompleted(categoryColor: Color) {
        confettiColor = categoryColor
        isConfettiActive = true

        // Reset confetti after animation completes - matches the new shorter duration
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.5) {
            isConfettiActive = false
        }
    }
}


struct DatePickerView: View {
    @Binding var selectedDate: Date
    @Environment(\.presentationMode) var presentationMode
    @State private var initialDate: Date?

    var body: some View {
        VStack {
            DatePicker(
                "Select Date",
                selection: $selectedDate,
                in: ...Date(),
                displayedComponents: .date
            )
            .datePickerStyle(.graphical)
            .padding()

            Spacer()
        }
        .navigationTitle("Choose Date")
        .toolbar(.hidden, for: .tabBar)
        .onAppear {
            initialDate = selectedDate
        }
        .onChange(of: selectedDate) { oldValue, newValue in
            // Only dismiss if this isn't the initial appearance
            if let initial = initialDate, newValue != initial {
                presentationMode.wrappedValue.dismiss()
            }
        }
    }
}

struct DailyHabitsView_Previews: PreviewProvider {
    static var previews: some View {
        DailyHabitsView(selectedDate: .constant(Date()))
            .environmentObject(HabitManager())
    }
}
