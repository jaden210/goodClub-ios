//
//  DynamicBackgroundView.swift
//  GoodClub
//
//  Created by AI Assistant on 2025-01-24.
//

import SwiftUI
import Combine

struct DynamicBackgroundView: View {
    @State private var currentDate = Date()
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    var body: some View {
        ZStack {
            // Dynamic gradient background
            LinearGradient(
                colors: Color.backgroundGradient(for: currentDate.weekday()),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // Full-screen blur layer for depth - respects accessibility settings
            if !reduceTransparency {
                Rectangle()
                    .fill(.ultraThinMaterial)
                    .ignoresSafeArea()
                    .opacity(0.3)
            }
        }
        .onReceive(Timer.publish(every: 3600, on: .main, in: .common).autoconnect()) { _ in
            // Update background every hour in case of day change
            currentDate = Date()
        }
    }
}

struct DynamicBackgroundView_Previews: PreviewProvider {
    static var previews: some View {
        DynamicBackgroundView()
    }
}
