import SwiftUI

/// Enhanced stat card with micro-animations and screen-time integration
struct EnhancedStatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    let progress: Double
    
    @State private var isAnimating = false
    @State private var pulseScale: CGFloat = 1.0
    @State private var rotationAngle: Double = 0.0
    @State private var showingTrend = false
    @State private var trendDirection: TrendDirection = .stable
    
    var body: some View {
        VStack(spacing: 12) {
            // Icon with enhanced animations
            ZStack {
                // Background glow
                Circle()
                    .fill(color.opacity(0.2))
                    .frame(width: 50, height: 50)
                    .scaleEffect(pulseScale)
                    .opacity(isAnimating ? 0.6 : 0.0)
                
                // Main icon
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                    .scaleEffect(isAnimating ? 1.1 : 1.0)
                    .rotationEffect(.degrees(rotationAngle))
            }
            
            // Value with trend indicator
            VStack(spacing: 4) {
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .scaleEffect(isAnimating ? 1.05 : 1.0)
                
                if showingTrend {
                    TrendIndicator(direction: trendDirection)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            
            // Title
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.center)
            
            // Enhanced progress bar
            enhancedProgressBar
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .padding(.horizontal, 12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.black.opacity(0.3))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(color.opacity(0.3), lineWidth: 1)
                )
        )
        .shadow(color: color.opacity(0.2), radius: 4, x: 0, y: 2)
        .onAppear {
            startIdleAnimation()
            determineTrend()
        }
        .onChange(of: progress) { oldValue, newValue in
            handleProgressChange(from: oldValue, to: newValue)
        }
    }
    
    // MARK: - Enhanced Progress Bar
    
    private var enhancedProgressBar: some View {
        VStack(spacing: 4) {
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Background track
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 8)
                    
                    // Progress fill with gradient
                    RoundedRectangle(cornerRadius: 6)
                        .fill(progressGradient)
                        .frame(width: geometry.size.width * progress, height: 8)
                        .animation(.easeInOut(duration: 1.0), value: progress)
                        .overlay(
                            // Shimmer effect
                            ShimmerEffect()
                                .opacity(isAnimating ? 0.3 : 0.0)
                        )
                    
                    // Threshold markers
                    if progress > 0.8 {
                        Rectangle()
                            .fill(Color.orange.opacity(0.6))
                            .frame(width: 2, height: 8)
                            .offset(x: geometry.size.width * 0.8 - 1)
                    }
                    
                    if progress > 0.95 {
                        Rectangle()
                            .fill(Color.red.opacity(0.6))
                            .frame(width: 2, height: 8)
                            .offset(x: geometry.size.width * 0.95 - 1)
                    }
                }
            }
            .frame(height: 8)
            
            // Progress percentage
            HStack {
                Text("\(Int(progress * 100))%")
                    .font(.caption2)
                    .foregroundColor(progressColor)
                    .fontWeight(.semibold)
                
                Spacer()
                
                // Status indicator
                StatusIndicator(progress: progress)
            }
        }
    }
    
    // MARK: - Helper Properties
    
    private var progressGradient: LinearGradient {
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
    
    private var progressColor: Color {
        if progress <= 0.3 {
            return .red
        } else if progress <= 0.7 {
            return .orange
        } else {
            return .green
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
    
    private func handleProgressChange(from oldValue: Double, to newValue: Double) {
        // Determine trend direction
        if newValue > oldValue {
            trendDirection = .increasing
        } else if newValue < oldValue {
            trendDirection = .decreasing
        } else {
            trendDirection = .stable
        }
        
        // Show trend indicator
        withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
            showingTrend = true
        }
        
        // Trigger pulse animation
        withAnimation(.easeInOut(duration: 0.3)) {
            pulseScale = 1.2
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation(.easeInOut(duration: 0.3)) {
                pulseScale = 1.0
            }
        }
        
        // Hide trend indicator after delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            withAnimation(.easeOut(duration: 0.3)) {
                showingTrend = false
            }
        }
        
        // Trigger rotation for significant changes
        if abs(newValue - oldValue) > 0.1 {
            withAnimation(.easeInOut(duration: 0.2)) {
                rotationAngle = 10
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                withAnimation(.easeInOut(duration: 0.2)) {
                    rotationAngle = -10
                }
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                withAnimation(.easeInOut(duration: 0.2)) {
                    rotationAngle = 0
                }
            }
        }
    }
    
    private func determineTrend() {
        // This would be determined by historical data
        // For now, we'll use a random trend
        let trends: [TrendDirection] = [.increasing, .decreasing, .stable]
        trendDirection = trends.randomElement() ?? .stable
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

struct TrendIndicator: View {
    let direction: TrendDirection
    
    var body: some View {
        HStack(spacing: 2) {
            Image(systemName: direction.icon)
                .font(.caption2)
                .foregroundColor(direction.color)
            
            Text(direction.text)
                .font(.caption2)
                .foregroundColor(direction.color)
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 2)
        .background(direction.color.opacity(0.2))
        .cornerRadius(4)
    }
}

struct StatusIndicator: View {
    let progress: Double
    
    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(statusColor)
                .frame(width: 6, height: 6)
            
            Text(statusText)
                .font(.caption2)
                .foregroundColor(statusColor)
        }
    }
    
    private var statusColor: Color {
        if progress <= 0.3 {
            return .red
        } else if progress <= 0.7 {
            return .orange
        } else {
            return .green
        }
    }
    
    private var statusText: String {
        if progress <= 0.3 {
            return "Low"
        } else if progress <= 0.7 {
            return "OK"
        } else {
            return "Good"
        }
    }
}

// MARK: - Supporting Enums

enum TrendDirection {
    case increasing
    case decreasing
    case stable
    
    var icon: String {
        switch self {
        case .increasing: return "arrow.up"
        case .decreasing: return "arrow.down"
        case .stable: return "minus"
        }
    }
    
    var text: String {
        switch self {
        case .increasing: return "Up"
        case .decreasing: return "Down"
        case .stable: return "Stable"
        }
    }
    
    var color: Color {
        switch self {
        case .increasing: return .green
        case .decreasing: return .red
        case .stable: return .gray
        }
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 16) {
        HStack(spacing: 12) {
            EnhancedStatCard(
                title: "Happiness",
                value: "85%",
                icon: "face.smiling.fill",
                color: .green,
                progress: 0.85
            )
            
            EnhancedStatCard(
                title: "Energy",
                value: "60%",
                icon: "bolt.fill",
                color: .yellow,
                progress: 0.60
            )
            
            EnhancedStatCard(
                title: "Health",
                value: "95%",
                icon: "heart.fill",
                color: .red,
                progress: 0.95
            )
        }
        
        HStack(spacing: 12) {
            EnhancedStatCard(
                title: "Trust",
                value: "75%",
                icon: "person.fill",
                color: .blue,
                progress: 0.75
            )
            
            EnhancedStatCard(
                title: "Attention",
                value: "30%",
                icon: "eye.fill",
                color: .purple,
                progress: 0.30
            )
            
            EnhancedStatCard(
                title: "Playful",
                value: "90%",
                icon: "gamecontroller.fill",
                color: .orange,
                progress: 0.90
            )
        }
    }
    .padding()
    .background(Color.black)
} 