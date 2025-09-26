//
//  RewardPopupView.swift
//  GoodClub
//
//  Created by AI Assistant on 2025-01-24.
//

import SwiftUI

struct RewardPopupView: View {
    let reward: EarnedReward
    @Binding var isPresented: Bool

    @State private var scale: CGFloat = 0.8
    @State private var opacity: Double = 0
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            // Semi-transparent background
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture {
                    dismissWithAnimation()
                }

            // Popup content
            VStack(spacing: 20) {
                // Confetti effect (simplified)
                ZStack {
                    ForEach(0..<20) { _ in
                        Circle()
                            .fill(Color.random)
                            .frame(width: 8, height: 8)
                            .offset(x: CGFloat.random(in: -100...100), y: CGFloat.random(in: -100...100))
                            .opacity(0.6)
                    }
                }
                .frame(height: 100)

                VStack(spacing: 16) {
                    Text("Prize Earned! 🎉")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)

                    ZStack {
                        Circle()
                            .fill(Color.yellow.opacity(0.2))
                            .frame(width: 120, height: 120)
                            .blur(radius: 10)

                        Circle()
                            .fill(.ultraThinMaterial)
                            .frame(width: 100, height: 100)
                            .shadow(color: Color.black.opacity(0.2), radius: 10, x: 0, y: 4)

                        Image(systemName: reward.iconName)
                            .font(.system(size: 40))
                            .foregroundColor(.primary)
                    }

                    Text(reward.name)
                        .font(.system(size: 24, weight: .semibold, design: .rounded))
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.center)

                    Text("Great job completing your \(reward.categoryName.lowercased()) goals!")
                        .font(.system(size: 16, weight: .regular, design: .rounded))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)

                    Button("Collect") {
                        dismissWithAnimation()
                    }
                    .buttonStyle(.glassProminent)
                    .controlSize(.large)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 40)
                    .padding(.top, 8)
                }
                .padding(32)
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(reduceTransparency ? Color(.systemBackground) : Color.clear)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24))
                        .shadow(color: Color.black.opacity(0.3), radius: 20, x: 0, y: 10)
                )
                .padding(.horizontal, 20)
            }
        }
        .opacity(opacity)
        .scaleEffect(scale)
        .onAppear {
            if reduceMotion {
                withAnimation(.easeOut(duration: 0.3)) {
                    scale = 1.0
                    opacity = 1.0
                }
            } else {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                    scale = 1.0
                    opacity = 1.0
                }
            }
        }
    }

    private func dismissWithAnimation() {
        if reduceMotion {
            withAnimation(.linear(duration: 0.1)) {
                scale = 0.8
                opacity = 0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                isPresented = false
            }
        } else {
            withAnimation(.easeOut(duration: 0.2)) {
                scale = 0.8
                opacity = 0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                isPresented = false
            }
        }
    }
}

extension Color {
    static var random: Color {
        Color(
            red: .random(in: 0...1),
            green: .random(in: 0...1),
            blue: .random(in: 0...1)
        )
    }
}

struct RewardPopupView_Previews: PreviewProvider {
    static var previews: some View {
        let sampleReward = EarnedReward(
            rewardId: UUID(),
            name: "Free Dessert",
            categoryName: "Health",
            iconName: "birthday.cake",
            earnedDate: Date()
        )

        ZStack {
            Color.gray.opacity(0.3).ignoresSafeArea()
            RewardPopupView(reward: sampleReward, isPresented: .constant(true))
        }
    }
}
