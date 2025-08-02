import SwiftUI

/// Enhanced mission card with animations and screen-time integration
struct EnhancedMissionCard: View {
    let mission: Mission
    @EnvironmentObject var rewardsViewModel: RewardsViewModel
    
    @State private var isAnimating = false
    @State private var pulseScale: CGFloat = 1.0
    @State private var showingCompletion = false
    @State private var progressAnimation: Double = 0.0
    
    var body: some View {
        HStack(spacing: 12) {
            // Mission icon with animations
            ZStack {
                // Background glow
                Circle()
                    .fill(mission.color.opacity(0.2))
                    .frame(width: 40, height: 40)
                    .scaleEffect(pulseScale)
                    .opacity(isAnimating ? 0.6 : 0.0)
                
                // Main icon
                Image(systemName: mission.type.iconName)
                    .font(.title3)
                    .foregroundColor(mission.color)
                    .scaleEffect(isAnimating ? 1.1 : 1.0)
            }
            
            // Mission info
            VStack(alignment: .leading, spacing: 4) {
                Text(mission.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                    .lineLimit(1)
                
                Text(mission.description)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
                    .lineLimit(2)
                
                // Progress bar
                progressBar
            }
            
            Spacer()
            
            // Rewards and completion
            VStack(alignment: .trailing, spacing: 8) {
                // Kibble reward
                HStack(spacing: 4) {
                    Image(systemName: "heart.fill")
                        .font(.caption2)
                        .foregroundColor(.orange)
                    
                    Text("\(mission.kibbleReward)")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                }
                
                // Progress indicator
                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.3), lineWidth: 3)
                        .frame(width: 30, height: 30)
                    
                    Circle()
                        .trim(from: 0, to: progressAnimation)
                        .stroke(mission.color, lineWidth: 3)
                        .rotationEffect(.degrees(-90))
                        .frame(width: 30, height: 30)
                        .animation(.easeInOut(duration: 1.0), value: progressAnimation)
                    
                    Text("\(Int(mission.progressPercentage * 100))%")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }
                
                // Completion status
                if mission.isCompleted {
                    completionBadge
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.black.opacity(0.3))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(mission.color.opacity(0.3), lineWidth: 1)
                )
        )
        .shadow(color: mission.color.opacity(0.2), radius: 4, x: 0, y: 2)
        .scaleEffect(showingCompletion ? 1.02 : 1.0)
        .onAppear {
            startIdleAnimation()
            animateProgress()
        }
        .onChange(of: mission.progressPercentage) { _, newValue in
            handleProgressUpdate(newValue)
        }
    }
    
    // MARK: - Progress Bar
    
    private var progressBar: some View {
        VStack(spacing: 2) {
            HStack {
                Text("\(mission.currentProgress)/\(mission.targetValue)")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.8))
                
                Spacer()
                
                if mission.isCompleted {
                    Text("Completed!")
                        .font(.caption2)
                        .fontWeight(.semibold)
                        .foregroundColor(.green)
                }
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Background track
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 4)
                    
                    // Progress fill
                    RoundedRectangle(cornerRadius: 2)
                        .fill(progressGradient)
                        .frame(width: geometry.size.width * progressAnimation, height: 4)
                        .animation(.easeInOut(duration: 1.0), value: progressAnimation)
                        .overlay(
                            // Shimmer effect
                            ShimmerEffect()
                                .opacity(isAnimating ? 0.3 : 0.0)
                        )
                }
            }
            .frame(height: 4)
        }
    }
    
    // MARK: - Completion Badge
    
    private var completionBadge: some View {
        HStack(spacing: 2) {
            Image(systemName: "checkmark.circle.fill")
                .font(.caption2)
                .foregroundColor(.green)
            
            Text("Done")
                .font(.caption2)
                .fontWeight(.semibold)
                .foregroundColor(.green)
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 2)
        .background(Color.green.opacity(0.2))
        .cornerRadius(8)
        .scaleEffect(showingCompletion ? 1.1 : 1.0)
        .animation(.spring(response: 0.6, dampingFraction: 0.7), value: showingCompletion)
    }
    
    // MARK: - Helper Properties
    
    private var progressGradient: LinearGradient {
        if mission.progressPercentage <= 0.3 {
            return LinearGradient(
                colors: [.red, .red.opacity(0.7)],
                startPoint: .leading,
                endPoint: .trailing
            )
        } else if mission.progressPercentage <= 0.7 {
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
    
    // MARK: - Animations
    
    private func startIdleAnimation() {
        // Gentle breathing animation
        Timer.scheduledTimer(withTimeInterval: 3.0, repeats: true) { _ in
            withAnimation(.easeInOut(duration: 1.5)) {
                isAnimating = true
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation(.easeInOut(duration: 1.5)) {
                    isAnimating = false
                }
            }
        }
    }
    
    private func animateProgress() {
        withAnimation(.easeInOut(duration: 1.0)) {
            progressAnimation = mission.progressPercentage
        }
    }
    
    private func handleProgressUpdate(_ newProgress: Double) {
        // Animate progress change
        withAnimation(.easeInOut(duration: 1.0)) {
            progressAnimation = newProgress
        }
        
        // Check for completion
        if newProgress >= 1.0 && !mission.isCompleted {
            triggerCompletionAnimation()
        }
        
        // Trigger pulse for progress updates
        withAnimation(.easeInOut(duration: 0.3)) {
            pulseScale = 1.2
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation(.easeInOut(duration: 0.3)) {
                pulseScale = 1.0
            }
        }
    }
    
    private func triggerCompletionAnimation() {
        // Haptic feedback
        HapticManager.shared.provideFeedback(for: .celebration, intensity: 3)
        
        // Visual feedback
        withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
            showingCompletion = true
        }
        
        // Reset after delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            withAnimation(.easeInOut(duration: 0.3)) {
                showingCompletion = false
            }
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

// MARK: - Mission Extensions

extension Mission {
    var color: Color {
        switch type {
        case .screenTime:
            return .blue
        case .interactions:
            return .green
        case .streak:
            return .orange
        case .achievement:
            return .purple
        case .custom:
            return .pink
        }
    }
}

extension MissionType {
    var iconName: String {
        switch self {
        case .screenTime:
            return "iphone"
        case .interactions:
            return "heart.fill"
        case .streak:
            return "flame.fill"
        case .achievement:
            return "trophy.fill"
        case .custom:
            return "star.fill"
        }
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 12) {
        EnhancedMissionCard(
            mission: Mission(
                id: UUID(),
                title: "Reduce Screen Time",
                description: "Spend less than 2 hours on your phone today",
                type: .screenTime,
                currentProgress: 1,
                targetValue: 2,
                kibbleReward: 25,
                isCompleted: false
            )
        )
        .environmentObject(RewardsViewModel())
        
        EnhancedMissionCard(
            mission: Mission(
                id: UUID(),
                title: "Play with Puppy",
                description: "Interact with your puppy 5 times today",
                type: .interactions,
                currentProgress: 3,
                targetValue: 5,
                kibbleReward: 30,
                isCompleted: false
            )
        )
        .environmentObject(RewardsViewModel())
        
        EnhancedMissionCard(
            mission: Mission(
                id: UUID(),
                title: "Maintain Streak",
                description: "Keep your 3-day streak going",
                type: .streak,
                currentProgress: 3,
                targetValue: 3,
                kibbleReward: 50,
                isCompleted: true
            )
        )
        .environmentObject(RewardsViewModel())
    }
    .padding()
    .background(Color.black)
} 