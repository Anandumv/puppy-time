import SwiftUI

/// Enhanced quick action card with screen-time integration and micro-animations
struct QuickActionCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let progress: Double?
    let action: () -> Void
    
    @State private var isPressed = false
    @State private var isAnimating = false
    @State private var pulseScale: CGFloat = 1.0
    @State private var showingProgress = false
    @State private var progressAnimation: Double = 0.0
    
    var body: some View {
        Button(action: {
            handleButtonPress()
        }) {
            VStack(alignment: .leading, spacing: 12) {
                // Header with icon and title
                HStack {
                    // Icon with enhanced animations
                    ZStack {
                        // Background glow
                        Circle()
                            .fill(color.opacity(0.2))
                            .frame(width: 40, height: 40)
                            .scaleEffect(pulseScale)
                            .opacity(isAnimating ? 0.6 : 0.0)
                        
                        // Main icon
                        Image(systemName: icon)
                            .font(.title3)
                            .foregroundColor(color)
                            .scaleEffect(isPressed ? 0.9 : 1.0)
                    }
                    
                    Spacer()
                    
                    // Action indicator
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                        .scaleEffect(isPressed ? 1.2 : 1.0)
                }
                
                // Content
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .lineLimit(1)
                    
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                        .lineLimit(2)
                }
                
                // Progress indicator (if applicable)
                if let progress = progress {
                    progressIndicator(progress: progress)
                }
                
                // Screen time integration
                if title.contains("Screen Time") {
                    screenTimeIndicator
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.black.opacity(0.3))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(color.opacity(0.3), lineWidth: 1)
                    )
            )
            .shadow(color: color.opacity(0.2), radius: 4, x: 0, y: 2)
            .scaleEffect(isPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: isPressed)
        }
        .onAppear {
            startIdleAnimation()
            if let progress = progress {
                animateProgress(to: progress)
            }
        }
    }
    
    // MARK: - Progress Indicator
    
    private func progressIndicator(progress: Double) -> some View {
        VStack(spacing: 4) {
            HStack {
                Text("Progress")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
                
                Spacer()
                
                Text("\(Int(progress * 100))%")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(progressColor(progress))
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Background track
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 6)
                    
                    // Progress fill
                    RoundedRectangle(cornerRadius: 4)
                        .fill(progressGradient(progress))
                        .frame(width: geometry.size.width * progressAnimation, height: 6)
                        .animation(.easeInOut(duration: 1.0), value: progressAnimation)
                        .overlay(
                            // Shimmer effect
                            ShimmerEffect()
                                .opacity(isAnimating ? 0.3 : 0.0)
                        )
                }
            }
            .frame(height: 6)
        }
    }
    
    // MARK: - Screen Time Indicator
    
    private var screenTimeIndicator: some View {
        HStack {
            Image(systemName: "clock")
                .font(.caption)
                .foregroundColor(.blue)
            
            Text("Daily Goal")
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))
            
            Spacer()
            
            // Time remaining indicator
            if let progress = progress {
                let remaining = 1.0 - progress
                if remaining > 0 {
                    Text("\(formatTimeRemaining(remaining)) left")
                        .font(.caption)
                        .foregroundColor(.green)
                } else {
                    Text("Over limit")
                        .font(.caption)
                        .foregroundColor(.red)
                }
            }
        }
        .padding(.top, 4)
    }
    
    // MARK: - Button Interactions
    
    private func handleButtonPress() {
        // Visual feedback
        withAnimation(.easeInOut(duration: 0.1)) {
            isPressed = true
        }
        
        // Haptic feedback
        HapticManager.shared.provideFeedback(for: .celebration, intensity: 1)
        
        // Trigger action
        action()
        
        // Reset press state
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            withAnimation(.easeInOut(duration: 0.1)) {
                isPressed = false
            }
        }
        
        // Trigger success animation
        triggerSuccessAnimation()
    }
    
    private func triggerSuccessAnimation() {
        // Pulse animation
        withAnimation(.easeInOut(duration: 0.3)) {
            pulseScale = 1.2
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation(.easeInOut(duration: 0.3)) {
                pulseScale = 1.0
            }
        }
    }
    
    // MARK: - Animations
    
    private func startIdleAnimation() {
        // Gentle breathing animation
        Timer.scheduledTimer(withTimeInterval: 4.0, repeats: true) { _ in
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
    
    private func animateProgress(to targetProgress: Double) {
        withAnimation(.easeInOut(duration: 1.0)) {
            progressAnimation = targetProgress
        }
    }
    
    // MARK: - Helper Methods
    
    private func progressColor(_ progress: Double) -> Color {
        if progress <= 0.3 {
            return .red
        } else if progress <= 0.7 {
            return .orange
        } else {
            return .green
        }
    }
    
    private func progressGradient(_ progress: Double) -> LinearGradient {
        if progress <= 0.3 {
            return LinearGradient(
                colors: [.red, .red.opacity(0.7)],
                startPoint: .leading,
                endPoint: .trailing
            )
        } else if progress <= 0.7 {
            return LinearGradient(
                colors: [.orange, .yellow],
                startPoint: .leading,
                endPoint: .trailing
            )
        } else {
            return LinearGradient(
                colors: [.green, .green.opacity(0.7)],
                startPoint: .leading,
                endPoint: .trailing
            )
        }
    }
    
    private func formatTimeRemaining(_ remaining: Double) -> String {
        // This would be calculated based on actual screen time data
        let hours = Int(remaining * 2) // Assuming 2-hour daily limit
        let minutes = Int((remaining * 2 - Double(hours)) * 60)
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

// MARK: - Supporting Views

struct ShimmerEffect: View {
    @State private var shimmerOffset: CGFloat = -200
    
    var body: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [
                        Color.clear,
                        Color.white.opacity(0.3),
                        Color.clear
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .offset(x: shimmerOffset)
            .onAppear {
                withAnimation(.linear(duration: 2.0).repeatForever(autoreverses: false)) {
                    shimmerOffset = 200
                }
            }
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 16) {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
            QuickActionCard(
                title: "Screen Time",
                subtitle: "1h 45m / 2h",
                icon: "iphone",
                color: .blue,
                progress: 0.875
            ) {
                print("Screen Time tapped")
            }
            
            QuickActionCard(
                title: "Rewards",
                subtitle: "125 Kibble",
                icon: "gift.fill",
                color: .purple,
                progress: nil
            ) {
                print("Rewards tapped")
            }
            
            QuickActionCard(
                title: "End Day",
                subtitle: "View Recap",
                icon: "moon.fill",
                color: .indigo,
                progress: nil
            ) {
                print("End Day tapped")
            }
            
            QuickActionCard(
                title: "Achievements",
                subtitle: "3 Unlocked",
                icon: "trophy.fill",
                color: .yellow,
                progress: 0.6
            ) {
                print("Achievements tapped")
            }
        }
    }
    .padding()
    .background(Color.black)
} 