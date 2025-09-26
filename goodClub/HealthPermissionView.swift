//
//  HealthPermissionView.swift
//  GoodClub
//
//  Created by AI Assistant on 2025-01-24.
//

import SwiftUI

struct HealthPermissionView: View {
    @EnvironmentObject var healthManager: HealthManager

    var body: some View {
        VStack(spacing: 30) {
            Image(systemName: "heart.circle.fill")
                .resizable()
                .frame(width: 100, height: 100)
                .foregroundColor(.red)
                .padding()

            Text("Welcome to GoodClub")
                .font(.title)
                .fontWeight(.bold)

            Text("Your AI Health Agent needs access to your health data to provide personalized insights and help you achieve your wellness goals.")
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            VStack(alignment: .leading, spacing: 15) {
                PermissionRow(icon: "figure.walk", title: "Activity Data", description: "Steps, workouts, and exercise")
                PermissionRow(icon: "moon.fill", title: "Sleep Data", description: "Sleep patterns and quality")
                PermissionRow(icon: "heart.fill", title: "Heart Rate", description: "Cardiovascular health metrics")
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(16)

            Button(action: {
                healthManager.requestAuthorization()
            }) {
                Text("Grant Health Access")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(16)
            }
            .padding(.horizontal)

            Text("Your privacy is protected. Data is processed locally and only used to provide personalized health insights.")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}

struct PermissionRow: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 30)
            VStack(alignment: .leading) {
                Text(title)
                    .font(.headline)
                Text(description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
    }
}
