//
//  goodClubWidget.swift
//  goodClubWidget
//
//  Created by Jaden Martin on 9/26/25.
//

import WidgetKit
import SwiftUI

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

struct Provider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(), configuration: ConfigurationAppIntent(), categories: [])
    }

    func snapshot(for configuration: ConfigurationAppIntent, in context: Context) async -> SimpleEntry {
        print("📸 Widget snapshot requested")
        let categories = loadCategories()
        return SimpleEntry(date: Date(), configuration: configuration, categories: categories)
    }

    func timeline(for configuration: ConfigurationAppIntent, in context: Context) async -> Timeline<SimpleEntry> {
        print("🔄 Widget timeline requested at \(Date())")
        let categories = loadCategories()
        let entry = SimpleEntry(date: Date(), configuration: configuration, categories: categories)

        // Update every hour for background checks (app will force updates immediately for task changes)
        let nextUpdate = Calendar.current.date(byAdding: .hour, value: 1, to: Date())!
        print("🕐 Widget next update scheduled for: \(nextUpdate)")
        
        return Timeline(entries: [entry], policy: .after(nextUpdate))
    }

    private func loadCategories() -> [WidgetCategory] {
        print("🔧 Widget: loadCategories() called")
        
        guard let sharedDefaults = UserDefaults(suiteName: "group.com.goodclub.shared") else {
            print("❌ Widget: Cannot create shared UserDefaults")
            return getSampleData()
        }
        
        print("🔧 Widget: Shared UserDefaults created successfully")
        
        // Check what keys exist
        let allKeys = sharedDefaults.dictionaryRepresentation().keys
        print("🔧 Widget: Available keys in shared defaults: \(Array(allKeys))")
        
        guard let data = sharedDefaults.data(forKey: "widget_categories") else {
            print("❌ Widget: No 'widget_categories' key found in shared data")
            print("❌ Widget: App is not writing data to app group properly")
            return getSampleData()
        }
        
        print("🔧 Widget: Found widget_categories data: \(data.count) bytes")
        print("🔧 Widget: First 100 chars of data: \(String(data: data, encoding: .utf8)?.prefix(100) ?? "invalid")")
        
        guard let categories = try? JSONDecoder().decode([WidgetCategory].self, from: data) else {
            print("❌ Widget: Failed to decode widget categories from \(data.count) bytes")
            return getSampleData()
        }
        
        print("✅ Widget: Successfully loaded \(categories.count) categories from shared data")
        for category in categories {
            print("   - \(category.name): \(category.completedCount)/\(category.targetCount) (\(category.iconName))")
        }
        
        return categories
    }
    
    
    private func getSampleData() -> [WidgetCategory] {
        print("🔧 Widget: Using sample data")
        return [
            WidgetCategory(id: UUID(), name: "Health", colorHex: "10B981", iconName: "cross.fill", completedCount: 3, targetCount: 4, percentage: 75.0),
            WidgetCategory(id: UUID(), name: "Love", colorHex: "EC4899", iconName: "heart.fill", completedCount: 2, targetCount: 3, percentage: 66.7),
            WidgetCategory(id: UUID(), name: "Body", colorHex: "3B82F6", iconName: "figure.run", completedCount: 1, targetCount: 2, percentage: 50.0),
            WidgetCategory(id: UUID(), name: "Mind", colorHex: "8B5CF6", iconName: "brain", completedCount: 2, targetCount: 3, percentage: 66.7),
            WidgetCategory(id: UUID(), name: "Productivity", colorHex: "F97316", iconName: "chart.bar.fill", completedCount: 1, targetCount: 3, percentage: 33.3),
            WidgetCategory(id: UUID(), name: "Relaxation", colorHex: "06B6D4", iconName: "moon.stars.fill", completedCount: 3, targetCount: 3, percentage: 100.0)
        ]
    }

//    func relevances() async -> WidgetRelevances<ConfigurationAppIntent> {
//        // Generate a list containing the contexts this widget is relevant in.
//    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let configuration: ConfigurationAppIntent
    var categories: [WidgetCategory]
}

struct WidgetCategory: Codable, Identifiable {
    let id: UUID
    let name: String
    let colorHex: String
    let iconName: String
    let completedCount: Int
    let targetCount: Int
    let percentage: Double

    var color: Color {
        Color(hex: colorHex)
    }
}

struct goodClubWidgetEntryView : View {
    var entry: Provider.Entry
    @Environment(\.widgetFamily) var widgetFamily

    var body: some View {
        let _ = print("🎨 Widget view rendering with \(entry.categories.count) categories at \(Date())")
        if entry.categories.isEmpty {
            Text("No categories yet")
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .containerBackground(Color.clear, for: .widget)
        } else {
            GeometryReader { geometry in
                let categoryCount = entry.categories.count

                if categoryCount == 5 {
                    // Special layout for 5 categories: 3 on top (33% width each), 2 on bottom (50% width each)
                    VStack(spacing: 0) {
                        // Top row: 3 categories, each taking 1/3 width and 1/2 height
                        HStack(spacing: 0) {
                            ForEach(entry.categories.prefix(3), id: \.id) { category in
                                CategoryTileView(category: category)
                                    .frame(width: geometry.size.width / 3, height: geometry.size.height / 2)
                                    .widgetURL(URL(string: "goodclub://category/\(category.name)"))
                            }
                        }
                        // Bottom row: 2 categories, each taking 1/2 width and 1/2 height
                        HStack(spacing: 0) {
                            ForEach(entry.categories.suffix(2), id: \.id) { category in
                                CategoryTileView(category: category)
                                    .frame(width: geometry.size.width / 2, height: geometry.size.height / 2)
                                    .widgetURL(URL(string: "goodclub://category/\(category.name)"))
                            }
                        }
                    }
                } else {
                    let (columns, rows) = calculateOptimalLayout(for: categoryCount)
                    let tileWidth = geometry.size.width / CGFloat(columns)
                    let tileHeight = geometry.size.height / CGFloat(rows)

                    LazyVGrid(columns: Array(repeating: GridItem(.fixed(tileWidth), spacing: 0), count: columns), spacing: 0) {
                        ForEach(entry.categories, id: \.id) { category in
                            CategoryTileView(category: category)
                                .frame(width: tileWidth, height: tileHeight)
                                .widgetURL(URL(string: "goodclub://category/\(category.name)"))
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipped()
            .ignoresSafeArea(.all)
            .containerBackground(Color.clear, for: .widget)
        }
    }
}

// Helper function to calculate optimal grid layout
func calculateOptimalLayout(for categoryCount: Int) -> (columns: Int, rows: Int) {
    switch categoryCount {
    case 0:
        return (1, 1)
    case 1:
        return (1, 1)  // Single category fills the whole widget
    case 2:
        return (2, 1)  // Two categories side by side
    case 3:
        return (3, 1)  // Three categories in a single row (no empty spaces)
    case 4:
        return (2, 2)  // Perfect 2x2 grid
    case 5:
        return (3, 2)  // 3x2 grid with one empty space
    case 6:
        return (3, 2)  // Perfect 3x2 grid
    case 7:
        return (4, 2)  // 4x2 grid with one empty space
    case 8:
        return (4, 2)  // Perfect 4x2 grid
    default:
        // For more than 8 categories, use 3 columns and calculate rows
        let rows = Int(ceil(Double(categoryCount) / 3.0))
        return (3, rows)
    }
}

struct CategoryTileView: View {
    let category: WidgetCategory
    
    private var progressPercentage: Double {
        guard category.targetCount > 0 else { return 0 }
        return Double(category.completedCount) / Double(category.targetCount)
    }

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [category.color, category.color.opacity(0.8)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            // Centered content
            ZStack {
                // Background semicircle
                SemicircleShape()
                    .stroke(Color.white.opacity(0.3), lineWidth: 4)
                    .frame(width: 60, height: 30)
                
                // Progress semicircle
                SemicircleShape()
                    .trim(from: 0, to: progressPercentage)
                    .stroke(Color.white, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .frame(width: 60, height: 30)
                    .animation(.easeInOut(duration: 0.8), value: progressPercentage)
                
                // Category icon in the center
                Group {
                    if !category.iconName.isEmpty {
                        Image(systemName: category.iconName)
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(.white)
                    } else {
                        Image(systemName: "circle.fill")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(.white)
                    }
                }
                .offset(y: 8) // Offset down slightly to center within semicircle
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct SemicircleShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.maxY)
        let radius = rect.width / 2
        
        // Draw semicircle from left to right (180 degrees to 0 degrees)
        path.addArc(center: center, radius: radius, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
        
        return path
    }
}

struct goodClubWidget: Widget {
    let kind: String = "goodClubWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: ConfigurationAppIntent.self, provider: Provider()) { entry in
            goodClubWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("GoodClub Categories")
        .description("Quick access to all your habit categories")
        .supportedFamilies([.systemMedium, .systemLarge])
        .contentMarginsDisabled()
    }
}

extension ConfigurationAppIntent {
    fileprivate static var sampleConfig: ConfigurationAppIntent {
        let intent = ConfigurationAppIntent()
        return intent
    }
}

#Preview(as: .systemMedium) {
    goodClubWidget()
} timeline: {
    SimpleEntry(date: Date.now, configuration: .sampleConfig, categories: [
        WidgetCategory(id: UUID(), name: "Health", colorHex: "10B981", iconName: "cross.fill", completedCount: 2, targetCount: 4, percentage: 50.0),
        WidgetCategory(id: UUID(), name: "Love", colorHex: "EC4899", iconName: "heart.fill", completedCount: 1, targetCount: 3, percentage: 33.3),
        WidgetCategory(id: UUID(), name: "Body", colorHex: "3B82F6", iconName: "figure.run", completedCount: 2, targetCount: 2, percentage: 100.0),
        WidgetCategory(id: UUID(), name: "Mind", colorHex: "8B5CF6", iconName: "brain", completedCount: 2, targetCount: 3, percentage: 66.7),
        WidgetCategory(id: UUID(), name: "Productivity", colorHex: "F97316", iconName: "chart.bar.fill", completedCount: 1, targetCount: 3, percentage: 33.3),
        WidgetCategory(id: UUID(), name: "Relaxation", colorHex: "06B6D4", iconName: "moon.stars.fill", completedCount: 3, targetCount: 3, percentage: 100.0)
    ])
    SimpleEntry(date: Date.now, configuration: .sampleConfig, categories: [])
}
