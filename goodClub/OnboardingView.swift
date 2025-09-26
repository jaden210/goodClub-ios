//
//  OnboardingView.swift
//  GoodClub
//
//  Created by AI Assistant on 2025-01-24.
//

import SwiftUI
import Combine

extension Bundle {
    var icon: UIImage? {
        if let icons = infoDictionary?["CFBundleIcons"] as? [String: Any],
           let primaryIcon = icons["CFBundlePrimaryIcon"] as? [String: Any],
           let iconFiles = primaryIcon["CFBundleIconFiles"] as? [String],
           let lastIcon = iconFiles.last {
            return UIImage(named: lastIcon)
        }
        return nil
    }
}

struct OnboardingCategorySelection: Identifiable {
    let id = UUID()
    let name: String
    let color: Color
    let icon: String
    var isSelected: Bool
    var tasks: [OnboardingTaskSelection]
    var targetCount: Int

    var selectedTasks: [OnboardingTaskSelection] {
        tasks.filter { $0.isSelected }
    }

    var validTargetCount: Int {
        get {
            // Ensure targetCount is within valid range
            let selectedCount = selectedTasks.count
            if selectedCount == 0 {
                return 0
            }
            return min(max(targetCount, 1), selectedCount)
        }
        set {
            targetCount = newValue
        }
    }
}

struct OnboardingTaskSelection: Identifiable {
    let id = UUID()
    let name: String
    let description: String
    var isSelected: Bool
}

struct OnboardingView: View {
    @EnvironmentObject var habitManager: HabitManager
    @State private var categories: [OnboardingCategorySelection] = []
    @State private var currentStep: Int = 0
    @State private var isComplete: Bool = false
    @State private var selectedTab: Int = 0
    @State private var logoRotation: Angle = .zero
    @State private var logoWobble: Angle = .zero
    @State private var showingCustomCategoryCreation = false
    @State private var categoryToEdit: HabitCategory?
    @State private var showingTaskManagement = false
    @State private var categoryForTaskManagement: HabitCategory?
    @Environment(\.presentationMode) var presentationMode

    let isSettingsMode: Bool

    init(isSettingsMode: Bool = false) {
        self.isSettingsMode = isSettingsMode
    }

    private let totalSteps = 3 // Welcome + Categories + Finish

    var body: some View {
        ZStack {
            // Dynamic background
            DynamicBackgroundView()

            if currentStep == 0 && !isSettingsMode {
                welcomeStep
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
            } else {
                categoriesStep
            }
        }
        .onAppear {
            if isSettingsMode {
                currentStep = 1 // Skip welcome step in settings mode
            }
            setupCategories()
            startLogoAnimation()
        }
        .fullScreenCover(isPresented: $isComplete) {
            ContentView()
        }
        .sheet(isPresented: $showingCustomCategoryCreation, onDismiss: {
            if isSettingsMode {
                loadCurrentCategoriesForSettings()
            }
        }) {
            CustomCategoryCreationView()
        }
        .sheet(item: $categoryToEdit, onDismiss: {
            if isSettingsMode {
                loadCurrentCategoriesForSettings()
            }
        }) { category in
            CustomCategoryCreationView(existingCategory: category)
        }
        .sheet(item: $categoryForTaskManagement, onDismiss: {
            if isSettingsMode {
                loadCurrentCategoriesForSettings()
            }
        }) { category in
            TaskManagementView(category: category)
        }
        .onReceive(NotificationCenter.default.publisher(for: .editCustomCategory)) { notification in
            if let category = notification.object as? HabitCategory {
                categoryToEdit = category
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .manageTasksForCategory)) { notification in
            if let category = notification.object as? HabitCategory {
                categoryForTaskManagement = category
            }
        }
    }

    private func startLogoAnimation() {
        // Subtle continuous wobble animation
        withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
            logoWobble = .degrees(2)
        }
    }

    private var welcomeStep: some View {
        VStack(spacing: 30) {
            Spacer()

            VStack(spacing: 20) {
                Image("Logo")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 120, maxHeight: 120)
                    .rotationEffect(logoRotation + logoWobble, anchor: .bottom)

                Text("Welcome to the Good Club")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)

                Text("As a member of the Good Club, you pledge to check in daily, crush your goals, and live your happiest life")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)
            }

            Spacer()

            Button(action: {
                withAnimation {
                    currentStep = 1
                }
            }) {
                Text("I Solemnly Swear")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
            .buttonStyle(.glassProminent)
            .padding(.horizontal)
        }
    }

    private var categoriesStep: some View {
        NavigationStack {
            TabView(selection: $selectedTab) {
                // Habits Tab
                habitsTab
                    .tabItem {
                        Label("Habits", systemImage: "checkmark.circle")
                    }
                    .tag(0)

                // Rewards Tab
                rewardsTab
                    .tabItem {
                        Label("Rewards", systemImage: "gift")
                    }
                    .tag(1)

                // Finish Tab - only show when not in settings mode
                if !isSettingsMode {
                    finishTab
                        .tabItem {
                            Label("Finish", image: "LogoTab")
                        }
                        .tag(2)
                }
            }
            .navigationTitle(navigationTitle)
            .navigationBarTitleDisplayMode(.large)
            .toolbar(isSettingsMode ? .hidden : .visible, for: .tabBar)
        }
    }

    private var navigationTitle: String {
        if !isSettingsMode {
            return "Setup"
        }

        switch selectedTab {
        case 0: return "Habits"
        case 1: return "Rewards and Motivation"
        default: return "Settings"
        }
    }

    private var habitsTab: some View {
        ScrollView(.vertical, showsIndicators: true) {
            LazyVStack(spacing: 20) {
                habitsHeaderView
                customCategoryButton
                categoriesListView
            }
        }
        .background(DynamicBackgroundView())
    }
    
    private var habitsHeaderView: some View {
        VStack(spacing: 10) {
            Text("Choose the areas of your life you want to improve and select the specific habits that apply to you. You'll commit to completing some of these habits each day. Customize your daily targets and task preferences for each category.")
                .font(.body)
                .multilineTextAlignment(.leading)
                .foregroundStyle(.secondary)
                .padding(.horizontal)
        }
        .padding(.top, 20)
    }
    
    @ViewBuilder
    private var customCategoryButton: some View {
        if isSettingsMode {
            Button(action: { showingCustomCategoryCreation = true }) {
                HStack {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 20, weight: .medium))
                    
                    Text("Create Custom Category")
                        .font(.headline)
                        .fontWeight(.medium)
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.accentColor)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding(.horizontal)
        }
    }
    
    private var categoriesListView: some View {
        VStack(spacing: 16) {
            ForEach($categories) { $category in
                categoryCardView(for: $category)
            }
        }
        .padding(.horizontal)
        .padding(.bottom, 40)
    }
    
    private func categoryCardView(for category: Binding<OnboardingCategorySelection>) -> some View {
        let changeHandler: (() -> Void)? = isSettingsMode ? { self.saveChanges() } : nil
        return CategoryCard(
            category: category,
            onCategoryChanged: changeHandler,
            isSettingsMode: isSettingsMode
        )
    }
    
    private func saveChanges() {
        // Save changes logic here
    }

    private var rewardsTab: some View {
        RewardsSettingsView(rewardSettings: habitManager.rewardSettings)
            .background(DynamicBackgroundView())
    }

    private var finishTab: some View {
        VStack {
            Spacer()

            VStack(spacing: 20) {
                Image("Logo")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 120, maxHeight: 120)

                Text("Welcome to the Good Club. Joining begins your journey to find the best version of you.")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)

                Text("Your habits and rewards are ready to help you grow. You can always return to settings to update your goals as you discover what works best for you.")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 32)
            }

            Spacer()

            Button(action: completeOnboarding) {
                Text("Join the Good Club")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
            .buttonStyle(.glassProminent)
            .disabled(!canComplete)
            .padding(.horizontal)
            .padding(.bottom, 20)
        }
        .background(DynamicBackgroundView())
    }

    private var canComplete: Bool {
        categories.contains { $0.isSelected && !$0.selectedTasks.isEmpty }
    }

    private func setupCategories() {
        if isSettingsMode {
            // In settings mode, load current categories and mark selected tasks
            loadCurrentCategoriesForSettings()
        } else {
            // In onboarding mode, use default categories
            setupDefaultCategories()
        }
    }

    private func setupDefaultCategories() {
        let defaultTemplates = HabitManager.getDefaultCategoryTemplates()
        
        // Define default selections for each category in onboarding
        let defaultSelections: [String: Set<String>] = [
            "Health": Set(["Don't eat before 9 AM", "Have a healthy Lunch", "Homecooked Dinner", "Don't eat after 7pm", "Drink at least 8 glasses of water", "Sleep for 7-9 hours"]),
            "Love": Set(["Give Affection", "Ask for Affection", "Sexy Time", "Be a Tease", "Go on a Date", "Give a genuine compliment to your partner", "Spend 10 minutes cuddling or holding hands"]),
            "Body": Set(["Go to the Gym", "Go on a Walk", "Outdoor Activity with someone", "Do 10 minutes of stretching exercises", "Achieve 10,000 steps in a day"]),
            "Mind": Set(["No phone 30min in morning", "No phone 30 min before bed", "Do something for yourself", "Don't talk or act out of anger", "No bad thoughts", "Call someone you love", "Read a book or article for 20 minutes", "Practice 5 minutes of deep breathing exercises"]),
            "Productivity": Set(["Make a to-do list for the day", "Finish one priority task from your list", "Spend 15 minutes consuming educational content", "Set a timer for 25 minutes of focused work without distractions", "Review your daily achievements before bed"]),
            "Relaxation": Set(["Meditate for 10 minutes using an app or timer", "Spend 15 minutes outside in a park or garden", "Dedicate 20 minutes to a personal hobby like reading or crafting", "Write three things you're grateful for in a journal", "Listen to your favorite playlist for at least 15 minutes", "Take a 15-minute warm bath or shower"])
        ]
        
        categories = defaultTemplates.map { template in
            let selectedTaskNames = defaultSelections[template.name] ?? Set()
            let tasks = template.habits.map { habit in
                OnboardingTaskSelection(
                    name: habit.name,
                    description: habit.description,
                    isSelected: selectedTaskNames.contains(habit.name)
                )
            }
            
            return OnboardingCategorySelection(
                name: template.name,
                color: template.color,
                icon: template.icon,
                isSelected: true,
                tasks: tasks,
                targetCount: template.targetCount
            )
        }
    }

    private func loadCurrentCategoriesForSettings() {
        let defaultTemplates = HabitManager.getDefaultCategoryTemplates()
        
        // Create a map of all available tasks from the templates
        let allTasksByCategory = Dictionary(uniqueKeysWithValues: defaultTemplates.map { template in
            (template.name, template.habits.map { habit in
                OnboardingTaskSelection(
                    name: habit.name,
                    description: habit.description,
                    isSelected: false
                )
            })
        })

        // Create categories based on current habit manager state
        categories = habitManager.categories.map { habitCategory in
            // Get all available tasks for this category
            let categoryTasks = allTasksByCategory[habitCategory.name] ?? []
            // Mark tasks that are currently selected in the habit category
            let selectedTaskNames = Set(habitCategory.habits.map { $0.name })

            let tasks = categoryTasks.map { task in
                OnboardingTaskSelection(
                    name: task.name,
                    description: task.description,
                    isSelected: selectedTaskNames.contains(task.name)
                )
            }

            return OnboardingCategorySelection(
                name: habitCategory.name,
                color: habitCategory.color,
                icon: habitCategory.icon,
                isSelected: true, // Currently active categories are selected
                tasks: tasks,
                targetCount: habitCategory.targetCount
            )
        }

        // Add any inactive categories (categories that exist in templates but aren't currently selected)
        let activeCategoryNames = Set(habitManager.categories.map { $0.name })
        let inactiveTemplates = defaultTemplates.filter { !activeCategoryNames.contains($0.name) }

        for template in inactiveTemplates {
            let tasks = template.habits.map { habit in
                OnboardingTaskSelection(
                    name: habit.name,
                    description: habit.description,
                    isSelected: false
                )
            }

            let category = OnboardingCategorySelection(
                name: template.name,
                color: template.color,
                icon: template.icon,
                isSelected: false,
                tasks: tasks,
                targetCount: template.targetCount
            )
            categories.append(category)
        }
    }


    private func saveChangesImmediately() {
        let selectedCategories = categories.filter { $0.isSelected }

        var habitCategories: [HabitCategory] = []

        for category in selectedCategories {
            let selectedHabits = category.selectedTasks.map { task in
                Habit(name: task.name, description: task.description)
            }

            let habitCategory = HabitCategory(
                name: category.name,
                color: category.color,
                icon: category.icon,
                targetCount: category.targetCount,
                habits: selectedHabits
            )

            habitCategories.append(habitCategory)
        }

        habitManager.setCategoriesFromOnboarding(habitCategories)
    }

    private func completeOnboarding() {
        let selectedCategories = categories.filter { $0.isSelected }

        var habitCategories: [HabitCategory] = []

        for category in selectedCategories {
            let selectedHabits = category.selectedTasks.map { task in
                Habit(name: task.name, description: task.description)
            }

            let habitCategory = HabitCategory(
                name: category.name,
                color: category.color,
                icon: category.icon,
                targetCount: category.targetCount,
                habits: selectedHabits
            )

            habitCategories.append(habitCategory)
        }

        habitManager.setCategoriesFromOnboarding(habitCategories)

        if isSettingsMode {
            // In settings mode, just dismiss the view
            presentationMode.wrappedValue.dismiss()
        } else {
            // In onboarding mode, complete setup
            UserDefaults.standard.set(true, forKey: "onboardingCompleted")
            
            // Schedule notifications now that onboarding is complete
            NotificationManager.shared.ensureNotificationsScheduled()
            
            isComplete = true
        }
    }
}

struct CategoryCard: View {
    @Binding var category: OnboardingCategorySelection
    @State private var isExpanded: Bool = false
    @State private var isFlipped: Bool = false
    @State private var flipRotation: Double = 0
    @State private var cardHeight: CGFloat = 0
    @State private var normalCardHeight: CGFloat = 0
    @State private var flippedCardHeight: CGFloat = 280
    @State private var showingDeleteAlert = false
    var onCategoryChanged: (() -> Void)? = nil
    var isSettingsMode: Bool = false

    private var categoryExplanation: String {
        switch category.name {
        case "Health":
            return "Your body is your temple. Health habits help you build sustainable energy, improve your physical wellbeing, and create the foundation for everything else in your life. When you fuel your body properly and get adequate rest, you show up better for yourself and everyone around you."
        case "Love":
            return "Love and intimacy are fundamental human needs. These habits strengthen your emotional and physical connection with your partner, building trust, passion, and deep companionship. Strong relationships are one of the biggest predictors of happiness and life satisfaction."
        case "Body":
            return "Physical fitness affects every aspect of your life - your energy, confidence, mental clarity, and longevity. Regular movement reduces stress, improves mood, and helps you feel strong and capable. Your body is designed to move and thrive."
        case "Mind":
            return "Mental wellness is the foundation of a good life. These habits help you manage stress, stay present, build meaningful connections, and develop emotional intelligence. A healthy mind creates space for joy, creativity, and purposeful living."
        case "Productivity":
            return "Productivity isn't about being busy - it's about being intentional with your time and energy. These habits help you focus on what matters, accomplish your goals, and create a sense of progress and achievement in your daily life."
        case "Relaxation":
            return "Rest and relaxation aren't luxuries - they're necessities. These habits help you recharge, process emotions, appreciate life, and maintain balance. Taking time to relax actually makes you more productive and happier in the long run."
        default:
            return "This category helps you build positive habits that contribute to your overall wellbeing and happiness."
        }
    }

    var body: some View {
        ZStack {
            if isFlipped {
                // Flipped card showing explanation
                flippedCardView
                    .rotation3DEffect(.degrees(flipRotation), axis: (x: 0, y: 1, z: 0))
                    .onTapGesture {
                        flipBack()
                    }
            } else {
                // Normal card view
                normalCardView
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
                            .onChange(of: geometry.size.height) { newHeight in
                                normalCardHeight = newHeight
                                if !isFlipped {
                                    cardHeight = newHeight
                                }
                            }
                        }
                    )
            }
        }
        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: flipRotation)
        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: isFlipped)
    }
    
    private var normalCardView: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Category Header
            HStack {
                Text(category.name)
                    .font(.title)

                // Help icon button
                Button(action: {
                    flipToExplanation()
                }) {
                    Image(systemName: "questionmark.circle.fill")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(category.color)
                        .symbolRenderingMode(.hierarchical)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Learn about \(category.name) category")
                .accessibilityHint("Tap to see why this category matters")

                Spacer()

                // Custom category management buttons (Settings Mode Only)
                if isSettingsMode && isCustomCategory {
                    HStack(spacing: 8) {
                        Button(action: editCategory) {
                            Image(systemName: "pencil")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundStyle(category.color)
                        }
                        .buttonStyle(.plain)
                        
                        Button(action: { showingDeleteAlert = true }) {
                            Image(systemName: "trash")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundStyle(.red)
                        }
                        .buttonStyle(.plain)
                    }
                }

                Toggle("", isOn: $category.isSelected)
                    .labelsHidden()
                    .tint(category.color)
                    .onChange(of: category.isSelected) { _ in
                        onCategoryChanged?()
                    }
            }

            if category.isSelected {
                // Target Count Picker - only show if there are selected tasks
                if !category.selectedTasks.isEmpty {
                    HStack {
                        Text("Complete")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        Picker("", selection: $category.validTargetCount) {
                            ForEach(1...category.selectedTasks.count, id: \.self) { count in
                                Text("\(count)").tag(count)
                            }
                        }
                        .pickerStyle(.menu)
                        .frame(width: 60)
                        .onChange(of: category.validTargetCount) { _ in
                            onCategoryChanged?()
                        }

                        Text("of \(category.selectedTasks.count) tasks per day")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                } else {
                    Text("No tasks selected")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                // Expand/Collapse Button and Task Management
                HStack {
                    Button(action: {
                        withAnimation {
                            isExpanded.toggle()
                        }
                    }) {
                        HStack {
                            Text(isExpanded ? "Hide Tasks" : "Customize Tasks")
                                .font(.subheadline)
                                .foregroundStyle(.blue)

                            Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                                .foregroundStyle(.blue)
                        }
                    }
                    
                    Spacer()
                    
                    // Task Management Button (Settings Mode Only)
                    if isSettingsMode {
                        Button(action: manageTasksForCategory) {
                            HStack(spacing: 4) {
                                Image(systemName: "list.bullet")
                                    .font(.system(size: 12, weight: .medium))
                                Text("Manage")
                                    .font(.caption)
                                    .fontWeight(.medium)
                            }
                            .foregroundStyle(category.color)
                        }
                        .buttonStyle(.plain)
                    }
                }

                // Tasks List
                if isExpanded {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach($category.tasks) { $task in
                            TaskRow(task: $task, color: category.color, onTaskChanged: onCategoryChanged)
                        }
                    }
                    .padding(.top, 8)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .alert("Delete Category", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                deleteCategory()
            }
        } message: {
            Text("Are you sure you want to delete '\(category.name)'? This will also remove all tasks and completion history for this category.")
        }
    }
    
    private var isCustomCategory: Bool {
        // For now, we'll check if this is a custom category by looking at the habit manager
        // In a real implementation, you might want to add this info to OnboardingCategorySelection
        return !["Health", "Love", "Body", "Mind", "Productivity", "Relaxation"].contains(category.name)
    }
    
    @EnvironmentObject private var habitManager: HabitManager
    @Environment(\.presentationMode) private var presentationMode
    
    private func editCategory() {
        // Find the actual HabitCategory in the habit manager
        if let actualCategory = habitManager.categories.first(where: { $0.name == category.name }) {
            // We need to pass this to the parent view somehow
            // For now, we'll use a notification
            NotificationCenter.default.post(
                name: .editCustomCategory,
                object: actualCategory
            )
        }
    }
    
    private func deleteCategory() {
        // Find the actual HabitCategory in the habit manager and delete it
        if let actualCategory = habitManager.categories.first(where: { $0.name == category.name && $0.isCustom }) {
            habitManager.deleteCustomCategory(actualCategory.id)
        }
    }
    
    private func manageTasksForCategory() {
        // Find the actual HabitCategory in the habit manager
        if let actualCategory = habitManager.categories.first(where: { $0.name == category.name }) {
            // We need to pass this to the parent view somehow
            // For now, we'll use a notification
            NotificationCenter.default.post(
                name: .manageTasksForCategory,
                object: actualCategory
            )
        }
    }
    
    private var flippedCardView: some View {
        VStack(spacing: 20) {
            // Category icon
            Image(systemName: category.icon)
                .font(.system(size: 50, weight: .light))
                .foregroundStyle(.white)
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
            
            // Category name
            Text(category.name)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            
            // Explanation text
            Text(categoryExplanation)
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.9))
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
            
            // Tap to return hint
            Text("Tap to return")
                .font(.system(size: 12, weight: .regular, design: .rounded))
                .foregroundStyle(.white.opacity(0.6))
                .textCase(.uppercase)
                .tracking(0.5)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 20)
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
                .shadow(color: category.color.opacity(0.3), radius: 8, x: 0, y: 4)
        )
    }
    
    private func flipToExplanation() {
        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
        
        // Start height transition immediately with the flip
        withAnimation(.easeIn(duration: 0.3)) {
            flipRotation = 90
            cardHeight = flippedCardHeight
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            isFlipped = true
            flipRotation = -90
            
            withAnimation(.easeOut(duration: 0.3)) {
                flipRotation = 0
            }
        }
    }
    
    private func flipBack() {
        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
        
        // Start height transition back to normal card size
        withAnimation(.easeIn(duration: 0.3)) {
            flipRotation = 90
            cardHeight = normalCardHeight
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

struct TaskRow: View {
    @Binding var task: OnboardingTaskSelection
    let color: Color
    var onTaskChanged: (() -> Void)? = nil

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Toggle("", isOn: $task.isSelected)
                .labelsHidden()
                .tint(color)
                .onChange(of: task.isSelected) { oldValue, newValue in
                    onTaskChanged?()
                }

            VStack(alignment: .leading, spacing: 2) {
                Text(task.name)
                    .font(.subheadline)
                    .fontWeight(.medium)

                if !task.description.isEmpty {
                    Text(task.description)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

struct OnboardingView_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingView()
            .environmentObject(HabitManager())
    }
}

// MARK: - Notification Extensions
extension Notification.Name {
    static let editCustomCategory = Notification.Name("editCustomCategory")
    static let manageTasksForCategory = Notification.Name("manageTasksForCategory")
}
