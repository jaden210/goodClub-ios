//
//  WeekProgressView.swift
//  GoodClub
//
//  Created by AI Assistant on 2025-01-24.
//

import SwiftUI

struct SpiderChartView: View {
    let data: [(category: String, percentage: Double, color: Color)]
    let maxValue: Double = 100.0
    let gridLevels: Int = 4

    private var angleStep: Double {
        2 * .pi / Double(data.count)
    }

    private func point(for index: Int, value: Double, maxRadius: Double) -> CGPoint {
        let angle = Double(index) * angleStep - .pi / 2 // Start from top
        let radius = value / maxValue * maxRadius
        let x = radius * cos(angle)
        let y = radius * sin(angle)
        return CGPoint(x: x, y: y)
    }

    private func gridPoint(for level: Int, index: Int, maxRadius: Double) -> CGPoint {
        let value = Double(level) / Double(gridLevels) * maxValue
        return point(for: index, value: value, maxRadius: maxRadius)
    }

    private func axisLabelPosition(for index: Int, maxRadius: Double) -> CGPoint {
        let angle = Double(index) * angleStep - .pi / 2
        let radius = maxRadius + 25.0 // Slightly outside the max radius
        let x = radius * cos(angle)
        let y = radius * sin(angle)
        return CGPoint(x: x, y: y)
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                let chartSize = min(geometry.size.width, geometry.size.height)
                let centerX = geometry.size.width / 2
                let centerY = geometry.size.height / 2
                let radius = chartSize * 0.35 // Use 35% of available space for the chart

                // Concentric circles (radar rings) - light theme
                ForEach(0..<gridLevels, id: \.self) { level in
                    let ringRadius = radius * Double(level + 1) / Double(gridLevels)
                    Circle()
                        .stroke(Color.secondary.opacity(0.3), lineWidth: 1)
                        .frame(width: ringRadius * 2, height: ringRadius * 2)
                        .position(x: centerX, y: centerY)
                }

                // Grid lines from center to vertices (radar spokes) - light theme
                ForEach(0..<data.count, id: \.self) { i in
                    Path { path in
                        path.move(to: CGPoint(x: centerX, y: centerY)) // Center point
                        let vertexPoint = gridPoint(for: gridLevels, index: i, maxRadius: radius)
                        path.addLine(to: CGPoint(x: centerX + vertexPoint.x, y: centerY + vertexPoint.y))
                    }
                    .stroke(Color.secondary.opacity(0.4), lineWidth: 1)
                }

                // Data polygon - light theme
                Path { path in
                    for i in 0..<data.count {
                        let point = self.point(for: i, value: data[i].percentage, maxRadius: radius)
                        let centeredPoint = CGPoint(x: centerX + point.x, y: centerY + point.y)
                        if i == 0 {
                            path.move(to: centeredPoint)
                        } else {
                            path.addLine(to: centeredPoint)
                        }
                    }
                    path.closeSubpath()
                }
                .fill(Color.accentPrimary.opacity(0.2))
                .overlay(
                    Path { path in
                        for i in 0..<data.count {
                            let point = self.point(for: i, value: data[i].percentage, maxRadius: radius)
                            let centeredPoint = CGPoint(x: centerX + point.x, y: centerY + point.y)
                            if i == 0 {
                                path.move(to: centeredPoint)
                            } else {
                                path.addLine(to: centeredPoint)
                            }
                        }
                        path.closeSubpath()
                    }
                    .stroke(Color.accentPrimary.opacity(0.8), lineWidth: 2)
                    .shadow(color: Color.accentPrimary.opacity(0.3), radius: 3)
                )

                // Data points - light theme
                ForEach(data.indices, id: \.self) { i in
                    let point = self.point(for: i, value: data[i].percentage, maxRadius: radius)
                    Circle()
                        .fill(data[i].color)
                        .frame(width: 8, height: 8)
                        .position(x: centerX + point.x, y: centerY + point.y)
                        .shadow(color: data[i].color.opacity(0.4), radius: 2)
                }

                // Axis labels - light theme
                ForEach(data.indices, id: \.self) { i in
                    let labelPosition = axisLabelPosition(for: i, maxRadius: radius)
                    Text(data[i].category)
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundColor(.primary)
                        .position(x: centerX + labelPosition.x, y: centerY + labelPosition.y)
                }

                // Center indicator - light theme
                Circle()
                    .fill(Color.accentPrimary.opacity(0.6))
                    .frame(width: 6, height: 6)
                    .position(x: centerX, y: centerY)
                    .shadow(color: Color.accentPrimary.opacity(0.3), radius: 2)
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .padding(20)
    }
}

struct WeekProgressView: View {
    @EnvironmentObject var habitManager: HabitManager
    @Binding var selectedDate: Date
    var scrollToCategory: String?
    @State private var currentQuote: (quote: String, author: String)? = nil
    @State private var isLoadingQuote = false
    @State private var scrollProxy: ScrollViewProxy?

    private var weeklyStats: (totalTasks: Int, completedTasks: Int, percentage: Double) {
        let calendar = Calendar.current
        let startOfWeek = selectedDate.startOfWeek()
        let today = Date()

        // Determine how many days to include in the calculation
        var daysToInclude = 7
        if calendar.isDate(startOfWeek, equalTo: today.startOfWeek(), toGranularity: .weekOfYear) {
            // This is the current week, only count up to today
            let weekday = calendar.component(.weekday, from: today)
            // weekday is 1 (Sunday) to 7 (Saturday), convert to 1-7 range starting Monday
            let adjustedWeekday = weekday == 1 ? 7 : weekday - 1
            daysToInclude = adjustedWeekday
        }

        // Calculate stats for the specified number of days
        let progress = habitManager.getWeeklyProgress(for: selectedDate, daysLimit: daysToInclude)
        let totalPossible = habitManager.categories.reduce(0) { $0 + ($1.targetCount * daysToInclude) }
        let totalCompleted = progress.values.reduce(0, +)
        let percentage = totalPossible > 0 ? Double(totalCompleted) / Double(totalPossible) * 100 : 0

        return (totalPossible, totalCompleted, percentage)
    }

    private var weeklyProgress: [String: Int] {
        habitManager.getWeeklyProgress(for: selectedDate)
    }

    private var spiderChartData: [(category: String, percentage: Double, color: Color)] {
        habitManager.categories.map { category in
            let completed = weeklyProgress[category.name] ?? 0
            let target = category.targetCount * 7
            let percentage = min(Double(completed) / Double(target), 1.0) * 100.0
            return (category: category.name, percentage: percentage, color: category.color)
        }
    }

    private var weekDays: [Date] {
        let startOfWeek = selectedDate.startOfWeek()
        return (0..<7).compactMap { dayOffset in
            Calendar.current.date(byAdding: .day, value: dayOffset, to: startOfWeek)
        }
    }

    var body: some View {
        ZStack {
            DynamicBackgroundView()

            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Top row with category rankings and progress/rewards
                        HStack(spacing: 16) {
                            // Category Ranking Card (half width, tall)
                            categoryRankingCard

                            VStack(spacing: 16) {
                                // Progress Circle Card (half width, top)
                                progressCircleCard

                                // Weekly Rewards Card (half width, bottom)
                                weeklyRewardsCard
                            }
                        }

                        // Motivational Quote Card
                        motivationalQuoteCard

                        // Spider Chart
                        spiderChartSection

                        // Category Progress Cards
                        categoryCardsSection

                        // Weekly Overview (full width)
                        weeklyOverviewSection
                    }
                    .padding(.vertical, 20)
                    .padding(.horizontal, 16)
                }
                .onAppear {
                    scrollProxy = proxy
                }
                .onChange(of: scrollToCategory) { _, newCategory in
                    if let category = newCategory {
                        scrollToCategoryCard(category, proxy: proxy)
                    }
                }
            }
        }
        .navigationTitle(weekTitle)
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
        .onReceive(NotificationCenter.default.publisher(for: .categoriesUpdated)) { _ in
            // Refresh the view when categories are updated
        }
    }

    private var weekTitle: String {
        let startOfWeek = selectedDate.startOfWeek()
        let endOfWeek = Calendar.current.date(byAdding: .day, value: 6, to: startOfWeek)!
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"

        if Calendar.current.component(.month, from: startOfWeek) == Calendar.current.component(.month, from: endOfWeek) {
            return "\(formatter.string(from: startOfWeek)) - \(Calendar.current.component(.day, from: endOfWeek))"
        } else {
            let endFormatter = DateFormatter()
            endFormatter.dateFormat = "MMM d"
            return "\(formatter.string(from: startOfWeek)) - \(endFormatter.string(from: endOfWeek))"
        }
    }

    private var progressCircleCard: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.2), lineWidth: 10)
                    .frame(width: 100, height: 100)

                Circle()
                    .trim(from: 0, to: weeklyStats.percentage / 100)
                    .stroke(Color.blue, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .frame(width: 100, height: 100)
                    .rotationEffect(.degrees(-90))

                VStack(spacing: 2) {
                    Text("\(Int(weeklyStats.percentage))")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(.blue)
                    Text("%")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(.blue)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
        )
    }

    private var weeklyRewardsCard: some View {
        let weeklyRewardsCount = getWeeklyEarnedRewardsCount()
        
        return VStack(spacing: 12) {
            HStack {
                Image(systemName: "gift.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.orange)
                
                Text("Rewards")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(.primary)
                
                Spacer()
            }
            
            VStack(spacing: 4) {
                Text("\(weeklyRewardsCount)")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(.orange)
                
                Text("earned this week")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(.secondary)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
        )
    }
    
    private var categoryRankingCard: some View {
        let rankedCategories = getRankedCategories()
        
        return VStack(spacing: 0) {
            ForEach(Array(rankedCategories.enumerated()), id: \.offset) { index, categoryData in
                categoryRankRow(rank: index + 1, categoryData: categoryData)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
    
    private var motivationalQuoteCard: some View {
        let topCategory = getRankedCategories().first
        let backgroundColor = topCategory?.category.color ?? .blue
        let displayQuote = currentQuote ?? generateFallbackQuote(for: topCategory?.category.name ?? "")
        
        return ZStack(alignment: .topLeading) {
            VStack(spacing: 12) {
                if isLoadingQuote {
                    // Loading state
                    HStack {
                        ProgressView()
                            .tint(.white)
                        Text("Finding inspiration...")
                            .font(.custom("Georgia", size: 17))
                            .fontWeight(.medium)
                            .foregroundColor(.white.opacity(0.8))
                            .italic()
                    }
                    .padding(.vertical, 8)
                } else {
                    // Quote text
                    Text(displayQuote.quote)
                        .font(.custom("Georgia", size: 17))
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .lineLimit(nil)
                        .italic()
                        .padding(.horizontal, 8)
                    
                    // Author attribution
                    HStack {
                        Spacer()
                        
                        Text("— \(displayQuote.author)")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.9))
                        
                        Spacer()
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            
            // Decorative quote mark overlay
            if !isLoadingQuote {
                Text("\"")
                    .font(.custom("Georgia", size: 36))
                    .fontWeight(.bold)
                    .foregroundColor(.white.opacity(0.3))
                    .offset(x: 12, y: 4)
            }
        }
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(backgroundColor)
                .shadow(color: backgroundColor.opacity(0.3), radius: 8, x: 0, y: 4)
        )
        .onAppear {
            loadQuoteIfNeeded()
        }
        .onChange(of: getRankedCategories().first?.category.name) { _, newCategory in
            if let category = newCategory {
                refreshQuoteForNewCategory(category)
            }
        }
    }

    private var spiderChartSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(spacing: 12) {
                SpiderChartView(data: spiderChartData)
                    .frame(maxWidth: .infinity)
                    .padding(EdgeInsets(top: 20, leading: 0, bottom: 20, trailing: 0))
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(.ultraThinMaterial)
                    .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 3)
            )
        }
    }

    private var categoryCardsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                ForEach(habitManager.categories) { category in
                    categoryProgressCard(for: category)
                        .id(category.name)
                }
            }
        }
    }

    private func categoryProgressCard(for category: HabitCategory) -> some View {
        let completed = weeklyProgress[category.name] ?? 0
        let target = category.targetCount * 7
        let percentage = min(Double(completed) / Double(target), 1.0)

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: getIconName(for: category.name))
                    .font(.system(size: 20))
                    .foregroundColor(category.color)
                    .frame(width: 24, height: 24)

                Text(category.name)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(.primary)

                Spacer()

                Text("\(Int(percentage * 100))%")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(category.color)
            }

            VStack(spacing: 8) {
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 6)

                    RoundedRectangle(cornerRadius: 3)
                        .fill(category.color)
                        .frame(width: max(percentage * 120, 0), height: 6)
                }

                HStack {
                    Text("\(completed)")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)

                    Text("of \(target)")
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
        )
    }

    private var weeklyOverviewSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(spacing: 12) {
                // Day headers
                HStack(spacing: 0) {
                    // Spacer to align with category names
                    Spacer()
                        .frame(width: 70)
                    
                    ForEach(weekDays.indices, id: \.self) { dayIndex in
                        if let date = weekDays[safe: dayIndex] {
                            let isToday = Calendar.current.isDateInToday(date)
                            let dayName = date.shortWeekdayName()

                            Text(dayName.prefix(3))
                                .font(.system(size: 12, weight: isToday ? .bold : .medium, design: .rounded))
                                .foregroundColor(isToday ? .blue : .secondary)
                                .frame(width: 35)
                        }
                    }
                }
                .padding(.horizontal, 16)

                // Category rows
                ForEach(habitManager.categories) { category in
                    categoryWeeklyRow(for: category)
                }
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(.ultraThinMaterial)
                    .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 3)
            )
        }
    }

    private func categoryWeeklyRow(for category: HabitCategory) -> some View {
        HStack(spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: getIconName(for: category.name))
                    .font(.system(size: 16))
                    .foregroundColor(category.color)
                    .frame(width: 16)

                Text(category.name)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(.primary)
            }
            .frame(width: 70, alignment: .leading)

            ForEach(weekDays.indices, id: \.self) { dayIndex in
                if let date = weekDays[safe: dayIndex] {
                    let completed = habitManager.getCompletedHabitsCount(categoryName: category.name, date: date)
                    let isMet = completed >= category.targetCount

                    Circle()
                        .fill(isMet ? category.color : Color.gray.opacity(0.2))
                        .frame(width: 12, height: 12)
                        .frame(width: 35)
                }
            }
        }
        .padding(.vertical, 4)
    }

    private func getIconName(for categoryName: String) -> String {
        switch categoryName.lowercased() {
        case "health":
            return "apple.logo"
        case "love":
            return "heart.fill"
        case "body":
            return "figure.run"
        case "mind":
            return "brain.head.profile"
        default:
            return "circle"
        }
    }
    
    private func getWeeklyEarnedRewardsCount() -> Int {
        let calendar = Calendar.current
        let startOfWeek = selectedDate.startOfWeek()
        
        return habitManager.earnedRewards.filter { reward in
            calendar.isDate(reward.earnedDate, equalTo: startOfWeek, toGranularity: .weekOfYear)
        }.count
    }
    
    private func getRankedCategories() -> [(category: HabitCategory, percentage: Double)] {
        return habitManager.categories
            .map { category in
                let completed = weeklyProgress[category.name] ?? 0
                let target = category.targetCount * 7
                let percentage = target > 0 ? (Double(completed) / Double(target)) * 100 : 0
                return (category: category, percentage: percentage)
            }
            .sorted { $0.percentage > $1.percentage }
    }
    
    private func loadQuoteIfNeeded() {
        guard let topCategory = getRankedCategories().first?.category.name else { return }
        
        // Only load if we don't have a quote
        if currentQuote == nil && !isLoadingQuote {
            fetchQuoteFromOpenAI(for: topCategory)
        }
    }
    
    private func refreshQuoteForNewCategory(_ newCategory: String) {
        // Clear current quote and fetch new one
        currentQuote = nil
        fetchQuoteFromOpenAI(for: newCategory)
    }
    
    private func fetchQuoteFromOpenAI(for categoryName: String) {
        guard !isLoadingQuote else { return }
        
        // Check if OpenAI is configured, otherwise use fallback immediately
        guard Config.isOpenAIEnabled else {
            self.currentQuote = generateFallbackQuote(for: categoryName)
            return
        }
        
        isLoadingQuote = true
        
        Task {
            do {
                let quote = try await callOpenAIForQuote(category: categoryName)
                await MainActor.run {
                    self.currentQuote = quote
                    self.isLoadingQuote = false
                }
            } catch {
                print("Failed to fetch quote from OpenAI: \(error)")
                print("Error details: \(error.localizedDescription)")
                await MainActor.run {
                    self.currentQuote = generateFallbackQuote(for: categoryName)
                    self.isLoadingQuote = false
                }
            }
        }
    }
    
    private func callOpenAIForQuote(category: String) async throws -> (quote: String, author: String) {
        guard Config.isOpenAIEnabled else {
            throw NSError(domain: "QuoteError", code: 3, userInfo: [NSLocalizedDescriptionKey: "OpenAI API key not configured"])
        }
        
        let apiKey = Config.openAIAPIKey
        let url = URL(string: "https://api.openai.com/v1/chat/completions")!
        
        let prompt = """
        Find me a real, inspirational quote from a famous person who is CURRENTLY ALIVE in 2025 that relates to \(category.lowercased()). 
        
        IMPORTANT: The person MUST be alive as of 2025. DO NOT include quotes from deceased people.
        
        Good examples of living people: Tony Robbins, Oprah Winfrey, Tim Cook, Elon Musk, Brené Brown, Gary Vaynerchuk, Michelle Obama, etc.
        
        The quote should be:
        - From someone who is verified to be ALIVE in 2025
        - Inspirational and motivational about \(category.lowercased())
        - Under 120 characters
        - Real (not made up)
        
        Please respond in EXACTLY this format with no additional text:
        QUOTE: [the actual quote]
        AUTHOR: [person's name]
        """
        
        let requestBody: [String: Any] = [
            "model": "gpt-3.5-turbo",
            "messages": [
                [
                    "role": "user",
                    "content": prompt
                ]
            ],
            "max_tokens": 150,
            "temperature": 0.7
        ]
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        // Debug the response
        if let httpResponse = response as? HTTPURLResponse {
            print("OpenAI API response status: \(httpResponse.statusCode)")
        }
        
        if let responseString = String(data: data, encoding: .utf8) {
            print("OpenAI API response: \(responseString)")
        }
        
        if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
            // Check for API error first
            if let error = json["error"] as? [String: Any],
               let message = error["message"] as? String {
                throw NSError(domain: "QuoteError", code: 2, userInfo: [NSLocalizedDescriptionKey: "OpenAI API Error: \(message)"])
            }
            
            if let choices = json["choices"] as? [[String: Any]],
               let firstChoice = choices.first,
               let message = firstChoice["message"] as? [String: Any],
               let content = message["content"] as? String {
                
                print("OpenAI response content: \(content)")
                return parseQuoteResponse(content)
            }
        }
        
        throw NSError(domain: "QuoteError", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to parse OpenAI response"])
    }
    
    private func parseQuoteResponse(_ response: String) -> (quote: String, author: String) {
        let lines = response.components(separatedBy: .newlines)
        var quote = ""
        var author = ""
        
        for line in lines {
            if line.hasPrefix("QUOTE:") {
                quote = String(line.dropFirst(6)).trimmingCharacters(in: .whitespaces)
            } else if line.hasPrefix("AUTHOR:") {
                author = String(line.dropFirst(7)).trimmingCharacters(in: .whitespaces)
            }
        }
        
        // Clean up quote marks if they're included
        quote = quote.trimmingCharacters(in: CharacterSet(charactersIn: "\"'"))
        
        return (quote: quote.isEmpty ? "Excellence is not a skill, it's an attitude." : quote,
                author: author.isEmpty ? "Anonymous" : author)
    }
    
    private func generateFallbackQuote(for categoryName: String) -> (quote: String, author: String) {
        let categoryQuotes: [String: [(quote: String, author: String)]] = [
            "Health": [
                ("Take care of your body. It's the only place you have to live.", "Jim Rohn"),
                ("Health is a state of complete harmony of the body, mind and spirit.", "B.K.S. Iyengar"),
                ("To keep the body in good health is a duty, otherwise we shall not be able to keep our mind strong and clear.", "Buddha"),
                ("The greatest wealth is health.", "Virgil"),
                ("Your body can stand almost anything. It's your mind that you have to convince.", "Anonymous")
            ],
            "Love": [
                ("Being deeply loved by someone gives you strength, while loving someone deeply gives you courage.", "Lao Tzu"),
                ("Love is not about how many days, months, or years you have been together. Love is about how much you love each other every single day.", "Anonymous"),
                ("The best thing to hold onto in life is each other.", "Audrey Hepburn"),
                ("Love is composed of a single soul inhabiting two bodies.", "Aristotle"),
                ("Where there is love there is life.", "Mahatma Gandhi")
            ],
            "Body": [
                ("Physical fitness is not only one of the most important keys to a healthy body, it is the basis of dynamic and creative intellectual activity.", "John F. Kennedy"),
                ("The body achieves what the mind believes.", "Napoleon Hill"),
                ("Strength does not come from physical capacity. It comes from an indomitable will.", "Mahatma Gandhi"),
                ("Take care of your body. It's the only place you have to live.", "Jim Rohn"),
                ("A healthy body is a guest chamber for the soul; a sick body is a prison.", "Francis Bacon")
            ],
            "Mind": [
                ("The mind is everything. What you think you become.", "Buddha"),
                ("A mind that is stretched by a new experience can never go back to its old dimensions.", "Oliver Wendell Holmes Jr."),
                ("The greatest revolution of our generation is the discovery that human beings, by changing the inner attitudes of their minds, can change the outer aspects of their lives.", "William James"),
                ("Education is the most powerful weapon which you can use to change the world.", "Nelson Mandela"),
                ("The only true wisdom is in knowing you know nothing.", "Socrates")
            ]
        ]
        
        let quotes = categoryQuotes[categoryName] ?? [
            ("Success is not final, failure is not fatal: it is the courage to continue that counts.", "Winston Churchill"),
            ("The only way to do great work is to love what you do.", "Steve Jobs"),
            ("Excellence is never an accident. It is always the result of high intention, sincere effort, and intelligent execution.", "Aristotle"),
            ("Don't watch the clock; do what it does. Keep going.", "Sam Levenson")
        ]
        
        return quotes.randomElement() ?? (quote: "The journey of a thousand miles begins with one step.", author: "Lao Tzu")
    }
    
    private func scrollToCategoryCard(_ categoryName: String, proxy: ScrollViewProxy) {
        // Scroll to the category progress cards section
        // Use the category name as the ID for scrolling
        withAnimation {
            proxy.scrollTo(categoryName, anchor: .center)
        }
    }

    private func categoryRankRow(rank: Int, categoryData: (category: HabitCategory, percentage: Double)) -> some View {
        let isSpecial = rank <= 3 && rank > 1  // Only 2nd and 3rd get borders
        let borderColor: Color = {
            switch rank {
            case 2: return .gray
            case 3: return Color.orange.opacity(0.8)
            default: return .clear
            }
        }()
        
        let rankIcon: String = {
            switch rank {
            case 1: return "trophy.fill"
            case 2: return "2.circle.fill"
            case 3: return "3.circle.fill"
            default: return "\(rank).circle"
            }
        }()
        
        let rankIconColor: Color = {
            switch rank {
            case 1: return .yellow
            default: return .white
            }
        }()
        
        return HStack(spacing: 8) {
            Image(systemName: rankIcon)
                .font(.system(size: rank <= 3 ? 16 : 14, weight: rank <= 3 ? .bold : .medium))
                .foregroundColor(rankIconColor)
                .frame(width: 20)
            
            Image(systemName: getIconName(for: categoryData.category.name))
                .font(.system(size: 12))
                .foregroundColor(.white)
                .frame(width: 16)
            
            Text(categoryData.category.name)
                .font(.system(size: 13, weight: rank <= 3 ? .semibold : .medium, design: .rounded))
                .foregroundColor(.white)
            
            Spacer()
        }
        .padding(.horizontal, 8)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(categoryData.category.color)
        .overlay(
            isSpecial ? 
            Rectangle()
                .stroke(borderColor, lineWidth: 2)
            : nil
        )
    }
}

extension Array {
    subscript(safe index: Index) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}

struct WeekProgressView_Previews: PreviewProvider {
    static var previews: some View {
        let habitManager = HabitManager()
        return WeekProgressView(selectedDate: .constant(Date()))
            .environmentObject(habitManager)
    }
}
