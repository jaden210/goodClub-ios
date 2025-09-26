//
//  AccessibilityHelpers.swift
//  GoodClub
//
//  Created by AI Assistant on 2025-01-24.
//

import SwiftUI

// MARK: - Accessibility Extensions

extension View {
    func accessibilityHapticFeedback(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) -> some View {
        self.onTapGesture {
            let generator = UIImpactFeedbackGenerator(style: style)
            generator.impactOccurred()
        }
    }

    func liquidSpringAnimation() -> some View {
        self
    }
}

// MARK: - Liquid Animation Modifiers

struct LiquidRippleModifier: ViewModifier {
    let isActive: Bool
    let color: Color

    @State private var rippleScale: CGFloat = 0
    @State private var rippleOpacity: Double = 0

    func body(content: Content) -> some View {
        ZStack {
            if isActive {
                Circle()
                    .fill(color.opacity(0.3))
                    .scaleEffect(rippleScale)
                    .opacity(rippleOpacity)
                    .animation(.easeOut(duration: 0.6), value: rippleScale)
                    .animation(.easeOut(duration: 0.6), value: rippleOpacity)
            }
            content
        }
        .onChange(of: isActive) {
            if $0 {
                withAnimation(.easeOut(duration: 0.3)) {
                    rippleScale = 3.0
                    rippleOpacity = 1.0
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                    rippleScale = 0
                    rippleOpacity = 0
                }
            }
        }
    }
}

extension View {
    func liquidRipple(isActive: Bool, color: Color) -> some View {
        self.modifier(LiquidRippleModifier(isActive: isActive, color: color))
    }
}

// MARK: - Glassmorphic Effects

struct GlassmorphicBackground: ViewModifier {
    let cornerRadius: CGFloat
    let opacity: Double

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(.ultraThinMaterial.opacity(opacity))
                    .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
            )
    }
}

extension View {
    func glassmorphic(cornerRadius: CGFloat = 16, opacity: Double = 1.0) -> some View {
        self.modifier(GlassmorphicBackground(cornerRadius: cornerRadius, opacity: opacity))
    }
}

// Accessibility labels are defined in individual view files
