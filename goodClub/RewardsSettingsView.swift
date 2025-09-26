//
//  RewardsSettingsView.swift
//  GoodClub
//
//  Created by AI Assistant on 2025-01-24.
//

import SwiftUI

struct RewardsSettingsView: View {
    @EnvironmentObject var habitManager: HabitManager
    @State private var rewardSettings: RewardSettings
    @State private var availableCheatRewards: [CheatReward] = []
    @State private var showingCreateCustomReward = false

    init(rewardSettings: RewardSettings) {
        self._rewardSettings = State(initialValue: rewardSettings)
        self._availableCheatRewards = State(initialValue: Self.getAllAvailableRewards(from: rewardSettings))
    }

    private static func getAllAvailableRewards(from rewardSettings: RewardSettings) -> [CheatReward] {
        // Start with default rewards
        var allRewards = getDefaultCheatRewards()

        // Add any custom rewards that aren't already in the defaults
        for customReward in rewardSettings.enabledCheatRewards + rewardSettings.disabledCheatRewards {
            if !allRewards.contains(where: { $0.name == customReward.name }) {
                allRewards.append(customReward)
            }
        }

        // Update enabled status based on current settings
        for i in 0..<allRewards.count {
            let rewardName = allRewards[i].name
            if rewardSettings.enabledCheatRewards.contains(where: { $0.name == rewardName }) {
                allRewards[i].isEnabled = true
            } else if rewardSettings.disabledCheatRewards.contains(where: { $0.name == rewardName }) {
                allRewards[i].isEnabled = false
            }
        }

        return allRewards
    }

    private static func getDefaultCheatRewards() -> [CheatReward] {
        return [
            CheatReward(
                name: "One Free Treat",
                description: "Enjoy any dessert, candy, or sweet treat",
                iconName: "birthday.cake.fill",
                category: "Food",
                isEnabled: false
            ),
            CheatReward(
                name: "One Free Binge Watch",
                description: "Watch one episode of any show or movie",
                iconName: "tv.fill",
                category: "Entertainment",
                isEnabled: false
            ),
            CheatReward(
                name: "Skip One Chore",
                description: "Skip any one household task or chore",
                iconName: "sparkles",
                category: "Household",
                isEnabled: false
            ),
            CheatReward(
                name: "Extra Screen Time",
                description: "30 minutes of additional phone/social media time",
                iconName: "iphone",
                category: "Digital",
                isEnabled: false
            ),
            CheatReward(
                name: "Sleep In",
                description: "Sleep in for an extra 30 minutes",
                iconName: "bed.double.fill",
                category: "Rest",
                isEnabled: false
            ),
            CheatReward(
                name: "Free Coffee/Drink",
                description: "Any coffee, soda, or favorite beverage",
                iconName: "cup.and.saucer.fill",
                category: "Beverage",
                isEnabled: false
            ),
            CheatReward(
                name: "Movie Night",
                description: "Watch a full movie (any length)",
                iconName: "film.fill",
                category: "Entertainment",
                isEnabled: false
            ),
            CheatReward(
                name: "Takeout Meal",
                description: "Order takeout or eat out at a restaurant",
                iconName: "fork.knife",
                category: "Food",
                isEnabled: false
            ),
            CheatReward(
                name: "Shopping Spree",
                description: "Buy something you've been wanting (reasonable limit)",
                iconName: "bag.fill",
                category: "Shopping",
                isEnabled: false
            ),
            CheatReward(
                name: "Game Time",
                description: "Play video games or any fun game for 30 minutes",
                iconName: "gamecontroller.fill",
                category: "Entertainment",
                isEnabled: false
            )
        ]
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header
                VStack(spacing: 10) {
                    Text("Turn on rewards to earn special 'cheats' when you complete your weekly habit goals. Choose which rewards you want to work towards below.")
                        .font(.body)
                        .multilineTextAlignment(.leading)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal)
                }
                .padding(.top, 20)

                // Enable Rewards Toggle
                VStack(alignment: .leading, spacing: 12) {
                    Toggle(isOn: $rewardSettings.isEnabled) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Enable Rewards")
                                .font(.headline)

                            Text("Earn special rewards by completing your weekly habit goals")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .tint(.blue)
                    .padding()
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .padding(.horizontal)
                }

                if rewardSettings.isEnabled {
                    // Cheat Rewards Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Available Rewards")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .padding(.horizontal)

                        Text("Choose which rewards you want to be able to earn. You can change these anytime.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal)

                        VStack(spacing: 8) {
                            ForEach($availableCheatRewards) { $reward in
                                CheatRewardRow(reward: $reward)
                            }
                        }
                        .padding(.horizontal)
                    }
                }

                // Create Custom Reward Button
                if rewardSettings.isEnabled {
                    Button(action: {
                        showingCreateCustomReward = true
                    }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Create Custom Reward")
                        }
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                    }
                    .padding(.horizontal)
                }

                Spacer(minLength: 20)
            }
        }
        .background(DynamicBackgroundView())
        .navigationBarTitleDisplayMode(.large)
        .sheet(isPresented: $showingCreateCustomReward) {
            CreateCustomRewardView { customReward in
                addCustomReward(customReward)
            }
        }
        .onDisappear {
            saveSettings()
        }
    }

    private func addCustomReward(_ customReward: CheatReward) {
        // Add the custom reward to the list of available rewards
        availableCheatRewards.append(customReward)

        // Enable it by default
        if let index = availableCheatRewards.firstIndex(where: { $0.id == customReward.id }) {
            availableCheatRewards[index].isEnabled = true
        }

        // Save settings to persist the custom reward
        saveSettings()
    }

    private func saveSettings() {
        // Separate enabled and disabled rewards
        rewardSettings.enabledCheatRewards = availableCheatRewards.filter { $0.isEnabled }
        rewardSettings.disabledCheatRewards = availableCheatRewards.filter { !$0.isEnabled }

        // Save to HabitManager
        habitManager.updateRewardSettings(rewardSettings)
    }
}

struct CheatRewardRow: View {
    @Binding var reward: CheatReward

    var body: some View {
        HStack(spacing: 12) {
            // Icon
            ZStack {
                Circle()
                    .fill(Color.accentColor.opacity(0.1))
                    .frame(width: 40, height: 40)

                Image(systemName: reward.iconName)
                    .foregroundStyle(Color.accentColor)
                    .font(.system(size: 18))
            }

            // Content
            VStack(alignment: .leading, spacing: 2) {
                Text(reward.name)
                    .font(.subheadline)
                    .fontWeight(.medium)

                Text(reward.description)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Text(reward.category)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color(.tertiarySystemFill))
                    .clipShape(Capsule())
            }

            Spacer()

            // Toggle
            Toggle("", isOn: $reward.isEnabled)
                .labelsHidden()
                .tint(Color.accentColor)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

struct CreateCustomRewardView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var rewardName = ""
    @State private var rewardDescription = ""
    @State private var selectedIcon = "star.fill"
    @State private var selectedCategory = "Custom"

    let onSave: (CheatReward) -> Void

    private let iconOptions = [
        "star.fill", "heart.fill", "crown.fill", "gem.fill",
        "cup.and.saucer.fill", "fork.knife", "gamecontroller.fill",
        "tv.fill", "film.fill", "music.note", "sparkles",
        "flame.fill", "leaf.fill", "moon.fill", "sun.max.fill",
        "car.fill", "airplane", "bag.fill", "gift.fill"
    ]

    private let categoryOptions = [
        "Custom", "Food", "Entertainment", "Shopping",
        "Digital", "Beverage", "Household", "Rest"
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Title
                    Text("Create Custom Reward")
                        .font(.title)
                        .fontWeight(.bold)
                        .padding(.top, 20)

                    // Name Input
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Reward Name")
                            .font(.headline)
                            .foregroundStyle(.primary)

                        TextField("Enter reward name", text: $rewardName)
                            .padding()
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                    }
                    .padding(.horizontal)

                    // Description Input
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Description")
                            .font(.headline)
                            .foregroundStyle(.primary)

                        TextField("Describe what this reward is", text: $rewardDescription)
                            .padding()
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                    }
                    .padding(.horizontal)

                    // Icon Selection
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Choose an Icon")
                            .font(.headline)
                            .foregroundStyle(.primary)

                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 16) {
                            ForEach(iconOptions, id: \.self) { iconName in
                                Button(action: {
                                    selectedIcon = iconName
                                }) {
                                    ZStack {
                                        Circle()
                                            .fill(selectedIcon == iconName ? Color.blue.opacity(0.2) : Color(.secondarySystemGroupedBackground))
                                            .frame(width: 50, height: 50)

                                        Image(systemName: iconName)
                                            .font(.system(size: 20))
                                            .foregroundStyle(selectedIcon == iconName ? .blue : .secondary)
                                    }
                                }
                            }
                        }
                        .padding()
                        .background(Color(.secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                    }
                    .padding(.horizontal)

                    // Category Selection
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Category")
                            .font(.headline)
                            .foregroundStyle(.primary)

                        Picker("Select Category", selection: $selectedCategory) {
                            ForEach(categoryOptions, id: \.self) { category in
                                Text(category).tag(category)
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                    }
                    .padding(.horizontal)

                    Spacer(minLength: 40)
                }
            }
            .background(DynamicBackgroundView())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        createReward()
                    }
                    .disabled(rewardName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }

    private func createReward() {
        let customReward = CheatReward(
            name: rewardName.trimmingCharacters(in: .whitespacesAndNewlines),
            description: rewardDescription.trimmingCharacters(in: .whitespacesAndNewlines),
            iconName: selectedIcon,
            category: selectedCategory,
            isEnabled: true
        )

        onSave(customReward)
        presentationMode.wrappedValue.dismiss()
    }
}

struct RewardsSettingsView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            RewardsSettingsView(rewardSettings: RewardSettings())
                .environmentObject(HabitManager())
        }
    }
}
