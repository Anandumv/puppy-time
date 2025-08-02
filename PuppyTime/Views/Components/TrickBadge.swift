import SwiftUI

/// Trick badge component for displaying and performing mastered tricks
struct TrickBadge: View {
    let trick: TrickType
    let onPerform: () -> Void
    
    @State private var isAnimating = false
    @State private var isPerforming = false
    @State private var pulseScale: CGFloat = 1.0
    @State private var rotationAngle: Double = 0.0
    @State private var showingSparkles = false
    
    var body: some View {
        Button(action: {
            performTrick()
        }) {
            VStack(spacing: 8) {
                // Trick icon with animations
                ZStack {
                    // Background glow
                    Circle()
                        .fill(trick.color.opacity(0.3))
                        .frame(width: 40, height: 40)
                        .scaleEffect(pulseScale)
                        .opacity(isAnimating ? 0.6 : 0.0)
                    
                    // Main trick icon
                    Image(systemName: trick.icon)
                        .font(.title3)
                        .foregroundColor(trick.color)
                        .scaleEffect(isPerforming ? 1.2 : 1.0)
                        .rotationEffect(.degrees(rotationAngle))
                        .animation(.easeInOut(duration: 0.3), value: isPerforming)
                }
                
                // Trick name
                Text(trick.displayName)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                
                // Difficulty indicator
                HStack(spacing: 2) {
                    ForEach(0..<trick.difficulty, id: \.self) { _ in
                        Image(systemName: "star.fill")
                            .font(.caption2)
                            .foregroundColor(trick.color)
                    }
                }
            }
            .frame(width: 60, height: 80)
            .padding(8)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.black.opacity(0.3))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(trick.color.opacity(0.5), lineWidth: 1)
                    )
            )
            .shadow(color: trick.color.opacity(0.3), radius: 4, x: 0, y: 2)
            .scaleEffect(isPerforming ? 1.05 : 1.0)
            .overlay(
                // Sparkle effect when performing
                if showingSparkles {
                    SparkleOverlay()
                        .transition(.scale.combined(with: .opacity))
                }
            )
        }
        .onAppear {
            startIdleAnimation()
        }
    }
    
    // MARK: - Trick Performance
    
    private func performTrick() {
        guard !isPerforming else { return }
        
        // Visual feedback
        withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
            isPerforming = true
            showingSparkles = true
        }
        
        // Haptic feedback
        HapticManager.shared.provideFeedback(for: .celebration, intensity: 2)
        
        // Trigger trick-specific animations
        triggerTrickAnimation()
        
        // Call the action
        onPerform()
        
        // Reset state after animation
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            withAnimation(.easeInOut(duration: 0.3)) {
                isPerforming = false
                showingSparkles = false
            }
        }
    }
    
    private func triggerTrickAnimation() {
        // Trick-specific animations
        switch trick {
        case .spin:
            withAnimation(.easeInOut(duration: 0.5)) {
                rotationAngle = 360
            }
            
        case .highFive:
            withAnimation(.easeInOut(duration: 0.2)) {
                rotationAngle = 15
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                withAnimation(.easeInOut(duration: 0.2)) {
                    rotationAngle = -15
                }
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                withAnimation(.easeInOut(duration: 0.2)) {
                    rotationAngle = 0
                }
            }
            
        case .roll:
            withAnimation(.easeInOut(duration: 0.6)) {
                rotationAngle = 180
            }
            
        case .jump:
            withAnimation(.easeInOut(duration: 0.3)) {
                pulseScale = 1.3
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.easeInOut(duration: 0.3)) {
                    pulseScale = 1.0
                }
            }
            
        case .dance:
            // Dance animation sequence
            for i in 0..<4 {
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.1) {
                    withAnimation(.easeInOut(duration: 0.1)) {
                        rotationAngle = i % 2 == 0 ? 10 : -10
                    }
                }
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                withAnimation(.easeInOut(duration: 0.2)) {
                    rotationAngle = 0
                }
            }
            
        case .bow:
            withAnimation(.easeInOut(duration: 0.4)) {
                rotationAngle = 45
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                withAnimation(.easeInOut(duration: 0.4)) {
                    rotationAngle = 0
                }
            }
        }
    }
    
    // MARK: - Idle Animations
    
    private func startIdleAnimation() {
        // Gentle breathing animation
        Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { _ in
            withAnimation(.easeInOut(duration: 2.0)) {
                isAnimating = true
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                withAnimation(.easeInOut(duration: 2.0)) {
                    isAnimating = false
                }
            }
        }
    }
}

// MARK: - Supporting Views

struct SparkleOverlay: View {
    @State private var sparkles: [Sparkle] = []
    
    var body: some View {
        ZStack {
            ForEach(sparkles, id: \.id) { sparkle in
                Image(systemName: "sparkle")
                    .font(.caption2)
                    .foregroundColor(sparkle.color)
                    .position(sparkle.position)
                    .opacity(sparkle.opacity)
                    .scaleEffect(sparkle.scale)
            }
        }
        .onAppear {
            createSparkles()
        }
    }
    
    private func createSparkles() {
        for i in 0..<6 {
            let sparkle = Sparkle()
            sparkles.append(sparkle)
            
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.1) {
                animateSparkle(sparkle)
            }
        }
    }
    
    private func animateSparkle(_ sparkle: Sparkle) {
        guard let index = sparkles.firstIndex(where: { $0.id == sparkle.id }) else { return }
        
        let angle = Double(index) * (2 * .pi / 6.0)
        let distance: CGFloat = 25
        
        withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
            sparkles[index].position.x += cos(angle) * distance
            sparkles[index].position.y += sin(angle) * distance
            sparkles[index].scale = 1.5
        }
        
        withAnimation(.easeOut(duration: 0.8).delay(0.4)) {
            sparkles[index].opacity = 0.0
            sparkles[index].scale = 0.5
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            sparkles.removeAll { $0.id == sparkle.id }
        }
    }
}

struct Sparkle {
    let id = UUID()
    var position: CGPoint = CGPoint(x: 30, y: 40) // Center of badge
    var color: Color = [Color.yellow, Color.white, Color.orange].randomElement() ?? .yellow
    var size: CGFloat = CGFloat.random(in: 6...10)
    var opacity: Double = 1.0
    var scale: CGFloat = 1.0
}

// MARK: - TrickType Extensions

extension TrickType {
    var icon: String {
        switch self {
        case .spin: return "arrow.clockwise"
        case .highFive: return "hand.raised.fill"
        case .roll: return "arrow.clockwise.circle"
        case .jump: return "arrow.up.circle"
        case .dance: return "music.note"
        case .bow: return "arrow.down.circle"
        }
    }
    
    var color: Color {
        switch self {
        case .spin: return .blue
        case .highFive: return .green
        case .roll: return .purple
        case .jump: return .orange
        case .dance: return .pink
        case .bow: return .yellow
        }
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 20) {
        Text("Mastered Tricks")
            .font(.headline)
            .foregroundColor(.white)
        
        LazyHGrid(rows: [GridItem(.flexible())], spacing: 12) {
            ForEach(TrickType.allCases, id: \.self) { trick in
                TrickBadge(trick: trick) {
                    print("Performing \(trick.displayName)")
                }
            }
        }
    }
    .padding()
    .background(Color.black)
} 