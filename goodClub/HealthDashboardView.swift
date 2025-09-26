//
//  HealthDashboardView.swift
//  GoodClub
//
//  Created by AI Assistant on 2025-01-24.
//

import SwiftUI
import HealthKit

struct HealthDashboardView: View {
    @EnvironmentObject var healthManager: HealthManager
    @StateObject private var aiAgent = AIAgent()

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header
                HStack {
                    Text("Your Health Dashboard")
                        .font(.title2)
                        .fontWeight(.bold)
                    Spacer()
                    Button(action: {
                        aiAgent.analyzeHealthData(healthManager: healthManager)
                    }) {
                        Image(systemName: "brain.head.profile")
                            .font(.title2)
                    }
                    .buttonStyle(.glass)
                }

                // Health Metrics Cards
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 15) {
                    HealthMetricCard(
                        title: "Steps Today",
                        value: String(format: "%.0f", healthManager.stepCount),
                        icon: "figure.walk",
                        color: .green
                    )

                    HealthMetricCard(
                        title: "Sleep Sessions",
                        value: "\(healthManager.sleepData.count)",
                        icon: "moon.fill",
                        color: .blue
                    )

                    HealthMetricCard(
                        title: "Workouts",
                        value: "\(healthManager.workoutData.count)",
                        icon: "flame.fill",
                        color: .orange
                    )

                    HealthMetricCard(
                        title: "Heart Rate",
                        value: healthManager.heartRateData.isEmpty ? "N/A" : "Active",
                        icon: "heart.fill",
                        color: .red
                    )
                }

                // AI Insights Section
                if !aiAgent.insights.isEmpty {
                    VStack(alignment: .leading, spacing: 15) {
                        Text("AI Health Insights")
                            .font(.title3)
                            .fontWeight(.bold)

                        ForEach(aiAgent.insights, id: \.self) { insight in
                            InsightCard(insight: insight)
                        }
                    }
                    .padding()
                    .background(.regularMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                }

                // Goals Section
                VStack(alignment: .leading, spacing: 15) {
                    Text("Today's Goals")
                        .font(.title3)
                        .fontWeight(.bold)

                    GoalCard(
                        title: "10,000 Steps",
                        progress: min(healthManager.stepCount / 10000, 1.0),
                        current: Int(healthManager.stepCount),
                        target: 10000
                    )

                    GoalCard(
                        title: "8 Hours Sleep",
                        progress: calculateSleepProgress(),
                        current: Int(calculateTotalSleepHours()),
                        target: 8
                    )
                }
            }
            .padding()
        }
        .navigationTitle("GoodClub")
        .onAppear {
            // Auto-analyze when view appears
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                aiAgent.analyzeHealthData(healthManager: healthManager)
            }
        }
    }

    private func calculateSleepProgress() -> Double {
        let totalHours = calculateTotalSleepHours()
        return min(totalHours / 8.0, 1.0)
    }

    private func calculateTotalSleepHours() -> Double {
        // Calculate total sleep hours from last night's sleep
        let totalSeconds = healthManager.sleepData
            .filter { $0.startDate > Calendar.current.date(byAdding: .day, value: -1, to: Date())! }
            .reduce(0) { $0 + $1.endDate.timeIntervalSince($1.startDate) }
        return totalSeconds / 3600.0
    }
}

struct HealthMetricCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack {
            Image(systemName: icon)
                .font(.title)
                .foregroundColor(color)
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(height: 100)
        .frame(maxWidth: .infinity)
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}

struct InsightCard: View {
    let insight: String

    var body: some View {
        HStack {
            Image(systemName: "lightbulb.fill")
                .foregroundColor(.yellow)
            Text(insight)
                .font(.body)
            Spacer()
        }
        .padding()
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

struct GoalCard: View {
    let title: String
    let progress: Double
    let current: Int
    let target: Int

    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Text(title)
                    .font(.headline)
                Spacer()
                Text("\(current)/\(target)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            ProgressView(value: progress)
                .progressViewStyle(LinearProgressViewStyle(tint: progress >= 1.0 ? .green : .blue))
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
