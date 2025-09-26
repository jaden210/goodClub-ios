//
//  CategoryCardView.swift
//  GoodClub
//
//  Created by AI Assistant on 2025-01-24.
//

import SwiftUI

struct CategoryCardView: View {
    let category: HabitCategory
    let completedCount: Int
    let date: Date
    let habitManager: HabitManager
    let onToggleHabit: (UUID) -> Void
    let onLongPressHabit: (UUID) -> Void
    let onGoalCompleted: ((Color) -> Void)?
    let isReadOnly: Bool

    @State private var isCelebrating = false
    @State private var glowIntensity: Double = 0
    @State private var cardInversion: Double = 0 // 0 = normal, 1 = inverted to category color
    @State private var celebrationScale: CGFloat = 1.0
    @State private var celebrationRotation: Double = 0.0
    @State private var isPermanentlyColored = false
    @State private var isFlipped = false
    @State private var flipRotation: Double = 0
    @State private var motivationalMessage = ""
    @State private var isLoadingMessage = false
    @State private var hasAppeared = false
    @State private var cardHeight: CGFloat = 0
    @State private var normalCardHeight: CGFloat = 0
    @State private var flippedCardHeight: CGFloat = 280
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    @EnvironmentObject var aiAgent: AIAgent

    private var progressPercentage: Double {
        min(Double(completedCount) / Double(category.targetCount), 1.0)
    }

    private var isGoalMet: Bool {
        completedCount >= category.targetCount
    }
    
    private var totalTasksCount: Int {
        habitManager.getTotalHabitsCount(categoryName: category.name)
    }
    
    private var allTasksCompleted: Bool {
        completedCount == totalTasksCount && totalTasksCount > 0
    }

    private var accessibilityLabel: String {
        "Category \(category.name), \(completedCount) of \(category.targetCount) tasks completed"
    }

    private var accessibilityHint: String {
        if isReadOnly {
            return "This date is read-only and cannot be modified"
        } else if allTasksCompleted {
            return "All tasks completed for this category! Double tap to see motivational message."
        } else if isGoalMet {
            return "Goal achieved for this category"
        } else {
            return "Complete \(category.targetCount - completedCount) more tasks to achieve goal"
        }
    }

    private var headerView: some View {
        HStack {
            Text(category.name)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundColor((isPermanentlyColored || allTasksCompleted) ? .white : .primary)

            // Read-only indicator
            if isReadOnly {
                Image(systemName: "lock.fill")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor((isPermanentlyColored || allTasksCompleted) ? .white.opacity(0.7) : .secondary)
            }

            Spacer()

            if allTasksCompleted {
                HStack(spacing: 6) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(isPermanentlyColored ? .white : .yellow)
                        .symbolRenderingMode(.hierarchical)
                    
                    Text("TAP")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor((isPermanentlyColored || allTasksCompleted) ? .white.opacity(0.9) : .secondary)
                        .tracking(1)
                }
                .opacity(isFlipped ? 0 : 1)
                .animation(.easeInOut(duration: 0.3), value: isFlipped)
            } else if isGoalMet {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor((isPermanentlyColored || allTasksCompleted) ? .white : category.color)
                    .symbolRenderingMode(.hierarchical)
            }
            

            Text(allTasksCompleted ? "\(completedCount)/\(totalTasksCount)" : "\(completedCount)/\(category.targetCount)")
                .font(.system(size: 17, weight: .medium, design: .rounded))
                .foregroundColor((isPermanentlyColored || allTasksCompleted) ? .white.opacity(0.9) : .secondary)
                .monospacedDigit()
        }
    }

    private var tasksListView: some View {
        VStack(spacing: 12) {
            ForEach(category.habits.filter { $0.isEnabled }) { habit in
                HabitRowView(
                    habit: habit,
                    isCompleted: habitManager.isHabitCompleted(habitId: habit.id, date: date),
                    categoryColor: category.color,
                    isPermanentlyColored: isPermanentlyColored,
                    allTasksCompleted: allTasksCompleted,
                    isReadOnly: isReadOnly,
                    onToggle: { onToggleHabit(habit.id) },
                    onLongPress: { onLongPressHabit(habit.id) }
                )
            }
        }
    }

    private var backgroundView: some View {
        ZStack {
            if reduceTransparency {
                RoundedRectangle(cornerRadius: 24)
                    .fill(
                        (isPermanentlyColored || allTasksCompleted) ?
                        category.color.opacity(0.9) :
                        Color(.systemBackground)
                    )
                    .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
            } else {
                RoundedRectangle(cornerRadius: 24)
                    .fill(
                        (isPermanentlyColored || allTasksCompleted) ?
                        AnyShapeStyle(category.color) :
                        AnyShapeStyle(.ultraThinMaterial)
                    )
                    .shadow(color: Color.black.opacity(0.15), radius: 12, x: 0, y: 6)
            }

            // Enhanced celebration glow effect
            if isGoalMet && !reduceTransparency {
                RoundedRectangle(cornerRadius: 24)
                    .fill(
                        RadialGradient(
                            colors: [
                                category.color.opacity(glowIntensity * 0.15),
                                category.color.opacity(glowIntensity * 0.05),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 10,
                            endRadius: 100
                        )
                    )
                    .blur(radius: 15)
                    .opacity(glowIntensity)
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(
                    isGoalMet ?
                    LinearGradient(
                        colors: [
                            category.color.opacity(0.4 + glowIntensity * 0.3),
                            category.color.opacity(0.2 + glowIntensity * 0.1)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ) :
                    LinearGradient(
                        colors: [Color.clear],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1.5
                )
        )
    }
    
    private var flippedCardView: some View {
        VStack(spacing: 20) {
            // Category icon
            Image(systemName: category.icon)
                .font(.system(size: 40, weight: .light))
                .foregroundColor(.white)
                .frame(width: 80, height: 80)
                .background(
                    Circle()
                        .fill(.white.opacity(0.2))
                        .background(
                            Circle()
                                .fill(.white.opacity(0.1))
                                .blur(radius: 10)
                        )
                )
            
            // "Perfect!" header
            Text("Perfect!")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .opacity(0.95)
            
            // Motivational message
            if isLoadingMessage {
                HStack(spacing: 8) {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(0.8)
                    Text("Getting your message...")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.8))
                }
            } else {
                Text(motivationalMessage)
                    .font(.system(size: 18, weight: .medium, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .opacity(0.9)
                    .lineSpacing(6)
                    .lineLimit(nil)
            }
            
            // Completion status
            Text("\(completedCount)/\(totalTasksCount) Tasks Complete")
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundColor(.white.opacity(0.7))
                .textCase(.uppercase)
                .tracking(1)
            
            // Tap to flip back hint
            Text("Tap to return")
                .font(.system(size: 12, weight: .regular, design: .rounded))
                .foregroundColor(.white.opacity(0.5))
                .textCase(.uppercase)
                .tracking(0.5)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    LinearGradient(
                        colors: [
                            category.color,
                            category.color.opacity(0.8)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(.white.opacity(0.1))
                        .background(
                            RoundedRectangle(cornerRadius: 24)
                                .fill(.white.opacity(0.05))
                                .blur(radius: 20)
                        )
                )
                .shadow(color: category.color.opacity(0.3), radius: 20, x: 0, y: 10)
        )
    }

    var body: some View {
        ZStack {
            if isFlipped {
                flippedCardView
                    .rotation3DEffect(.degrees(flipRotation), axis: (x: 0, y: 1, z: 0))
                    .onTapGesture {
                        flipBack()
                    }
            } else {
                VStack(alignment: .leading, spacing: 16) {
                    headerView
                    tasksListView
                }
                .padding(20)
                .background(backgroundView)
                .rotation3DEffect(.degrees(flipRotation), axis: (x: 0, y: 1, z: 0))
                .background(
                    GeometryReader { geometry in
                        Color.clear
                            .onAppear {
                                normalCardHeight = geometry.size.height
                                if cardHeight == 0 {
                                    cardHeight = normalCardHeight
                                }
                            }
                            .onChange(of: geometry.size.height) { _, newHeight in
                                normalCardHeight = newHeight
                                if !isFlipped {
                                    cardHeight = newHeight
                                }
                            }
                    }
                )
                .onTapGesture {
                    if allTasksCompleted && !isFlipped {
                        flipToMotivationalMessage()
                    }
                }
            }
        }
        .frame(height: isFlipped ? nil : cardHeight)
        .scaleEffect(celebrationScale)
        .rotation3DEffect(.degrees(celebrationRotation), axis: (x: 0, y: 1, z: 0))
        .animation(reduceMotion ? .none : .spring(response: 0.5, dampingFraction: 0.7), value: isCelebrating)
        .animation(reduceMotion ? .none : .spring(response: 0.3, dampingFraction: 0.6), value: celebrationScale)
        .animation(reduceMotion ? .none : .spring(response: 0.4, dampingFraction: 0.5), value: celebrationRotation)
        .animation(reduceMotion ? .none : .spring(response: 0.6, dampingFraction: 0.8), value: flipRotation)
        .animation(reduceMotion ? .none : .spring(response: 0.6, dampingFraction: 0.8), value: isFlipped)
        .animation(reduceMotion ? .none : .spring(response: 0.6, dampingFraction: 0.8), value: cardHeight)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityHint(accessibilityHint)
        .onAppear {
            // Set permanent colored state for read-only dates that met goals
            if isReadOnly && isGoalMet {
                isPermanentlyColored = true
                // Also set celebration state to prevent any animations
                isCelebrating = true
            }
            // Set permanent colored state for non-read-only dates that have completed all tasks
            if !isReadOnly && allTasksCompleted {
                isPermanentlyColored = true
            }
            hasAppeared = true
        }
        .onChange(of: isGoalMet) { oldValue, newValue in
            // Only celebrate if the view has appeared, the goal state changed from false to true,
            // we're not already celebrating, and it's not read-only
            if hasAppeared && newValue && !oldValue && !isCelebrating && !isReadOnly {
                celebrateGoal()
            }
        }
        .onChange(of: allTasksCompleted) { oldValue, newValue in
            if newValue && !oldValue && !isReadOnly {
                // Automatically flip when all tasks are completed
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    flipToMotivationalMessage()
                }
            }
        }
        .padding(.horizontal, 16)
    }

    private func celebrateGoal() {
        isCelebrating = true

        // Immediately set card to permanent colored state
        isPermanentlyColored = true

        // Only trigger confetti if not read-only
        if !isReadOnly {
            onGoalCompleted?(category.color)
        }

        // Haptic feedback for celebration
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)

        if reduceMotion {
            // Simple celebration for reduced motion
            withAnimation(.easeInOut(duration: 0.3)) {
                glowIntensity = 1.0
                celebrationScale = 1.05
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                withAnimation(.easeOut(duration: 0.2)) {
                    glowIntensity = reduceTransparency ? 0 : 0.6 // Keep higher glow permanently
                    celebrationScale = 1.0
                }
                isCelebrating = false
            }
        } else {
            // Immediate color change, then shake animation
            withAnimation(.spring(response: 0.2, dampingFraction: 0.7)) {
                glowIntensity = 1.0
            }

            // Subtle shake animation while colored
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.spring(response: 0.2, dampingFraction: 0.8)) {
                    celebrationScale = 1.08
                    celebrationRotation = -3
                }

                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    withAnimation(.spring(response: 0.2, dampingFraction: 0.8)) {
                        celebrationRotation = 3
                    }

                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                        withAnimation(.spring(response: 0.2, dampingFraction: 0.8)) {
                            celebrationRotation = -2
                        }

                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                            withAnimation(.spring(response: 0.2, dampingFraction: 0.8)) {
                                celebrationRotation = 2
                            }

                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                                    celebrationRotation = 0
                                    celebrationScale = 1.02
                                    glowIntensity = reduceTransparency ? 0 : 0.6 // Settle to permanent glow
                                }

                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                                    withAnimation(.easeOut(duration: 0.3)) {
                                        celebrationScale = 1.0
                                    }
                                    isCelebrating = false
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    
    private func flipToMotivationalMessage() {
        guard !isFlipped else { return }
        
        // Haptic feedback for the flip
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
        // Start loading the message
        isLoadingMessage = true
        aiAgent.generateMotivationalMessage(for: category.name) { message in
            motivationalMessage = message
            isLoadingMessage = false
        }
        
        if reduceMotion {
            // Simple flip for reduced motion
            withAnimation(.easeInOut(duration: 0.3)) {
                isFlipped = true
            }
        } else {
            // 3D flip animation with height transition
            withAnimation(.easeIn(duration: 0.3)) {
                flipRotation = 90
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                isFlipped = true
                flipRotation = -90
                
                withAnimation(.easeOut(duration: 0.3)) {
                    flipRotation = 0
                }
            }
        }
    }
    
    private func flipBack() {
        guard isFlipped else { return }
        
        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
        
        if reduceMotion {
            // Simple flip for reduced motion
            withAnimation(.easeInOut(duration: 0.3)) {
                isFlipped = false
            }
        } else {
            // 3D flip animation back with height transition
            withAnimation(.easeIn(duration: 0.3)) {
                flipRotation = 90
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                isFlipped = false
                flipRotation = -90
                
                withAnimation(.easeOut(duration: 0.3)) {
                    flipRotation = 0
                }
            }
        }
    }

}

struct HabitRowView: View {
    let habit: Habit
    let isCompleted: Bool
    let categoryColor: Color
    let isPermanentlyColored: Bool
    let allTasksCompleted: Bool
    let isReadOnly: Bool
    let onToggle: () -> Void
    let onLongPress: () -> Void

    @State private var isAnimating = false
    @State private var rippleScale: CGFloat = 0
    @State private var rippleOpacity: Double = 0

    private var accessibilityLabel: String {
        let completionStatus = isCompleted ? "Completed" : "Not completed"
        return "\(habit.name), \(completionStatus)"
    }

    private var accessibilityHint: String {
        if isReadOnly {
            return "This date is read-only and cannot be modified"
        } else {
            return "Double tap to toggle completion status"
        }
    }

    var body: some View {
        HStack(spacing: 16) {
            // Checkbox button with liquid ripple effect
            ZStack {
                // Ripple effect
                Circle()
                    .fill(categoryColor.opacity(0.3))
                    .frame(width: 32, height: 32)
                    .scaleEffect(rippleScale)
                    .opacity(rippleOpacity)
                    .animation(.easeOut(duration: 0.6), value: rippleScale)
                    .animation(.easeOut(duration: 0.6), value: rippleOpacity)

                Button(action: {
                    // Don't allow interaction if read-only
                    guard !isReadOnly else { return }
                    
                    // Haptic feedback
                    let generator = UIImpactFeedbackGenerator(style: .medium)
                    generator.impactOccurred()

                    // Liquid fill animation
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                        isAnimating = true
                    }

                    // Ripple effect
                    withAnimation(.easeOut(duration: 0.3)) {
                        rippleScale = 2.5
                        rippleOpacity = 1
                    }

                    onToggle()

                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            isAnimating = false
                        }
                    }

                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                        rippleScale = 0
                        rippleOpacity = 0
                    }
                }) {
                    ZStack {
                        // Outline circle for uncompleted habits
                        if !isCompleted {
                            Circle()
                                .stroke(categoryColor.opacity(0.6), lineWidth: 2)
                                .frame(width: 32, height: 32)
                        }

                        Circle()
                            .fill(isCompleted ?
                                  categoryColor.opacity(isReadOnly ? 0.7 : 0.9) :
                                  Color(.systemGray5).opacity(0.1))
                            .frame(width: 32, height: 32)
                            .shadow(color: isCompleted ? categoryColor.opacity(isReadOnly ? 0.2 : 0.4) : .clear,
                                   radius: isAnimating ? 8 : 4, x: 0, y: isAnimating ? 4 : 2)
                            .scaleEffect(isAnimating ? 1.15 : 1.0)

                        if isCompleted {
                            Image(systemName: "checkmark")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                                .scaleEffect(isAnimating ? 1.2 : 1.0)
                                .transition(.scale.combined(with: .opacity))
                        }
                    }
                }
                .buttonStyle(.plain)
            }

            // Task name with liquid text animation - now also clickable
            Button(action: {
                // Don't allow interaction if read-only
                guard !isReadOnly else { return }
                
                // Haptic feedback
                let generator = UIImpactFeedbackGenerator(style: .medium)
                generator.impactOccurred()

                // Liquid fill animation
                withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                    isAnimating = true
                }

                // Ripple effect
                withAnimation(.easeOut(duration: 0.3)) {
                    rippleScale = 2.5
                    rippleOpacity = 1
                }

                onToggle()

                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        isAnimating = false
                    }
                }

                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                    rippleScale = 0
                    rippleOpacity = 0
                }
            }) {
                Text(habit.name)
                    .font(.system(size: 17, weight: .regular, design: .rounded))
                    .foregroundColor((isPermanentlyColored || allTasksCompleted) ? .white : (isCompleted ? categoryColor : .primary))
                    .lineSpacing(4)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .opacity(isAnimating && isCompleted ? 0.7 : 1.0)
                    .animation(.easeInOut(duration: 0.3), value: isAnimating)
            }
            .buttonStyle(.plain)

            Spacer()
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle())
        .accessibilityLabel(accessibilityLabel)
        .accessibilityHint(accessibilityHint)
        .accessibilityAction(named: "Toggle completion") {
            if !isReadOnly {
                onToggle()
            }
        }
        .onLongPressGesture {
            if !isReadOnly {
                let generator = UIImpactFeedbackGenerator(style: .heavy)
                generator.impactOccurred()
                onLongPress()
            }
        }
    }
}

struct CategoryCardView_Previews: PreviewProvider {
    static var previews: some View {
        let sampleCategory = HabitCategory(
            name: "Health",
            color: .healthGreen,
            icon: "apple.logo",
            targetCount: 4,
            habits: [
                Habit(name: "Don't Eat before 9 AM", description: "Start your day properly"),
                Habit(name: "Have a Healthy Lunch", description: "Nutritious midday meal"),
                Habit(name: "Homecooked Dinner", description: "Prepare dinner at home"),
                Habit(name: "Don't Eat after 7pm", description: "No late night eating")
            ]
        )

        ZStack {
            Color.gray.opacity(0.1).ignoresSafeArea()
            CategoryCardView(
                category: sampleCategory,
                completedCount: 4,
                date: Date(),
                habitManager: HabitManager(),
                onToggleHabit: { _ in },
                onLongPressHabit: { _ in },
                onGoalCompleted: nil,
                isReadOnly: false
            )
            .environmentObject(AIAgent())
        }
    }
}
