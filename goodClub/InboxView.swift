//
//  InboxView.swift
//  GoodClub
//
//  Created by AI Assistant on 2025-01-24.
//

import SwiftUI

struct InboxView: View {
    @EnvironmentObject var habitManager: HabitManager

    @State private var selectedReward: EarnedReward?

    private var unredeemedRewards: [EarnedReward] {
        habitManager.earnedRewards.filter { !$0.isRedeemed }.sorted { $0.earnedDate > $1.earnedDate }
    }

    var body: some View {
        ZStack {
            DynamicBackgroundView()

            ScrollView {
                VStack(spacing: 20) {
                    // Header description
                    VStack(spacing: 10) {
                        Text("Tap to redeem your earned prizes!")
                            .font(.body)
                            .multilineTextAlignment(.leading)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal)
                    }
                    .padding(.top, 20)

                    // Rewards list
                    if unredeemedRewards.isEmpty {
                        emptyStateView
                    } else {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                            ForEach(unredeemedRewards) { reward in
                                RewardCardView(reward: reward) {
                                    selectedReward = reward
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                }
                .padding(.bottom, 20)
            }
        }
        .navigationTitle("Rewards")
        .navigationBarTitleDisplayMode(.large)
        .sheet(item: $selectedReward) { reward in
            RedeemRewardSheet(reward: reward, selectedReward: $selectedReward)
                .environmentObject(habitManager)
                .presentationDetents([.medium])
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "gift")
                .font(.system(size: 60))
                .foregroundColor(.secondary.opacity(0.5))

            Text("No rewards available")
                .font(.system(size: 20, weight: .semibold, design: .rounded))
                .foregroundColor(.secondary)

            Text("Complete your weekly goals to earn prizes!")
                .font(.system(size: 16, weight: .regular, design: .rounded))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity, minHeight: 300)
        .padding(.top, 60)
    }

}

struct RewardCardView: View {
    let reward: EarnedReward
    let onTap: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(reward.isRedeemed ?
                          Color.gray.opacity(0.3) :
                          Color.yellow.opacity(0.2))
                    .frame(width: 80, height: 80)
                    .blur(radius: reward.isRedeemed ? 0 : 8)

                Circle()
                    .fill(.ultraThinMaterial)
                    .frame(width: 70, height: 70)
                    .shadow(color: Color.black.opacity(0.2), radius: 8, x: 0, y: 4)

                Image(systemName: reward.iconName)
                    .font(.system(size: 30))
                    .foregroundColor(reward.isRedeemed ? .secondary : .primary)

                if reward.isRedeemed {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.green)
                        .offset(x: 25, y: -25)
                }
            }

            Text(reward.name)
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundColor(reward.isRedeemed ? .secondary : .primary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
                .opacity(reward.isRedeemed ? 0.6 : 1.0)
        )
        .onTapGesture {
            onTap()
        }
    }
}

struct RedeemRewardSheet: View {
    let reward: EarnedReward
    @Binding var selectedReward: EarnedReward?
    @EnvironmentObject var habitManager: HabitManager

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                VStack(spacing: 16) {
                    Image(systemName: reward.iconName)
                        .font(.system(size: 60))
                        .foregroundColor(.primary)

                    Text(reward.name)
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.center)

                    if reward.isRedeemed {
                        Text("Already redeemed")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundColor(.green)
                    }
                }
                .padding(.vertical, 20)

                Spacer()
            }
            .padding()
            .navigationTitle(reward.isRedeemed ? "Reward Details" : "Redeem Reward")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(action: {
                        selectedReward = nil
                    }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .buttonStyle(.glass)
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button(reward.isRedeemed ? "Done" : "Redeem") {
                        if !reward.isRedeemed {
                            habitManager.redeemReward(reward, notes: nil)
                        }
                        selectedReward = nil
                    }
                    .buttonStyle(.glassProminent)
                    .disabled(reward.isRedeemed)
                }
            }
        }
    }
}

struct InboxView_Previews: PreviewProvider {
    static var previews: some View {
        let habitManager = HabitManager()
        // Add some sample rewards for preview
        let sampleReward = EarnedReward(
            rewardId: UUID(),
            name: "Free Dessert",
            categoryName: "Health",
            iconName: "birthday.cake",
            earnedDate: Date()
        )
        habitManager.earnedRewards = [sampleReward]

        return InboxView()
            .environmentObject(habitManager)
    }
}
