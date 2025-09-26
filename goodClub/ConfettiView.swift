//
//  ConfettiView.swift
//  GoodClub
//
//  Created by AI Assistant on 2025-01-24.
//

import SwiftUI

struct ConfettiView: View {
    let categoryColor: Color
    let isActive: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var particles: [ConfettiParticle] = []

    private let particleCount = 80

    var body: some View {
        ZStack {
            ForEach(particles) { particle in
                Circle()
                    .fill(particle.color)
                    .frame(width: particle.size, height: particle.size)
                    .position(particle.position)
                    .opacity(particle.opacity)
                    .scaleEffect(particle.scale)
                    .rotationEffect(.degrees(particle.rotation))
            }
        }
        .ignoresSafeArea()
        .onChange(of: isActive) { oldValue, newValue in
            if newValue && !reduceMotion {
                startConfetti()
            }
        }
    }

    private func startConfetti() {
        // Get screen bounds from environment or fallback
        let screenBounds = UIScreen.main.bounds

        // Create particles
        particles = (0..<particleCount).map { _ in
            ConfettiParticle(
                id: UUID(),
                color: randomConfettiColor(),
                initialPosition: CGPoint(
                    x: screenBounds.width / 2,
                    y: screenBounds.height / 2
                )
            )
        }

        // Phase 1: Pop animation - particles shoot up and outward quickly
        withAnimation(.easeOut(duration: 0.3)) {
            for i in particles.indices {
                particles[i].startPopAnimation()
            }
        }

        // Phase 2: Fall animation - particles continue falling down with gravity
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            withAnimation(.easeIn(duration: 2.5)) {
                for i in particles.indices {
                    particles[i].startFallAnimation()
                }
            }
        }

        // Gradually reduce opacity during fall
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation(.easeIn(duration: 1.5)) {
                for i in particles.indices {
                    particles[i].opacity = 0.1
                }
            }
        }

        // Remove particles after animation
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
            withAnimation(.easeIn(duration: 0.5)) {
                particles.removeAll()
            }
        }
    }

    private func randomConfettiColor() -> Color {
        // More vibrant colors for dramatic iMessage-like reactions
        let colors: [Color] = [
            categoryColor,
            categoryColor.opacity(0.9),
            categoryColor.opacity(0.7),
            Color.white.opacity(0.95),
            Color.yellow,
            Color.pink,
            Color.cyan,
            Color.mint,
            Color.purple.opacity(0.8),
            Color.orange
        ]
        return colors.randomElement() ?? categoryColor
    }
}

struct ConfettiParticle: Identifiable {
    let id: UUID
    let color: Color
    let initialPosition: CGPoint
    var position: CGPoint = .zero
    var opacity: Double = 1.0
    var scale: CGFloat = 1.0
    var rotation: Double = 0.0
    var size: CGFloat = 8
    var popPosition: CGPoint = .zero
    var fallPosition: CGPoint = .zero

    init(id: UUID, color: Color, initialPosition: CGPoint) {
        self.id = id
        self.color = color
        self.initialPosition = initialPosition
        self.position = initialPosition
        self.size = CGFloat.random(in: 6...20)

        // Calculate pop and fall positions
        calculatePopAndFallPositions()
    }

    private mutating func calculatePopAndFallPositions() {
        let screenBounds = UIScreen.main.bounds
        let screenHeight = screenBounds.height

        // Pop phase: shoot up and outward
        let popDistance = CGFloat.random(in: 50...150)
        let popAngle = Double.random(in: -Double.pi/3...Double.pi/3) // -60 to 60 degrees
        let popX = initialPosition.x + popDistance * cos(popAngle)
        let popY = initialPosition.y - popDistance * abs(sin(popAngle)) // Always shoot up
        popPosition = CGPoint(x: popX, y: popY)

        // Fall phase: continue falling down with some horizontal drift
        let fallDistance = CGFloat.random(in: screenHeight * 0.3...screenHeight * 0.8)
        let fallDrift = CGFloat.random(in: -100...100)
        fallPosition = CGPoint(x: popX + fallDrift, y: popY + fallDistance)
    }

    mutating func startPopAnimation() {
        // First phase: pop up and outward
        self.position = popPosition
        self.opacity = 1.0
        self.scale = CGFloat.random(in: 1.0...2.5)
        self.rotation = Double.random(in: -180...180)
    }

    mutating func startFallAnimation() {
        // Second phase: fall down
        self.position = fallPosition
        self.opacity = 0.0
        self.scale *= 0.8 // Slightly shrink while falling
        self.rotation += Double.random(in: -90...90) // Additional rotation while falling
    }
}
