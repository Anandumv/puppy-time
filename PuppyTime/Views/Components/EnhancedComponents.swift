import SwiftUI

// MARK: - Brain Rot Allowance Bar

struct BrainRotAllowanceBar: View {
    let used: TimeInterval
    let total: TimeInterval
    let chewToys: Int
    
    private var usagePercentage: Double {
        min(used / total, 1.0)
    }
    
    private var remainingTime: TimeInterval {
        max(total - used, 0)
    }
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Text("Brain Rot Allowance")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                
                Spacer()
                
                HStack(spacing: 8) {
                    // Chew toys indicator
                    HStack(spacing: 4) {
                        ForEach(0..<min(chewToys, 5), id: \.self) { _ in
                            Image(systemName: "gamecontroller.fill")
                                .font(.caption2)
                                .foregroundColor(.orange)
                        }
                        
                        if chewToys > 5 {
                            Text("+\(chewToys - 5)")
                                .font(.caption2)
                                .foregroundColor(.orange)
                        }
                    }
                    
                    Text(formatTime(remainingTime))
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(remainingTime > 0 ? .white : .red)
                }
            }
            
            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.white.opacity(0.2))
                        .frame(height: 8)
                        .cornerRadius(4)
                    
                    Rectangle()
                        .fill(getProgressColor())
                        .frame(width: geometry.size.width * usagePercentage, height: 8)
                        .cornerRadius(4)
                        .animation(.easeInOut(duration: 0.3), value: usagePercentage)
                }
            }
            .frame(height: 8)
        }
        .padding()
        .background(Color.black.opacity(0.3))
        .cornerRadius(16)
    }
    
    private func getProgressColor() -> Color {
        if usagePercentage <= 0.8 {
            return .green
        } else if usagePercentage <= 1.0 {
            return .yellow
        } else {
            return .red
        }
    }
    
    private func formatTime(_ seconds: TimeInterval) -> String {
        let hours = Int(seconds) / 3600
        let minutes = (Int(seconds) % 3600) / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

// MARK: - Enhanced Interaction Button

struct EnhancedInteractionButton: View {
    let icon: String
    let label: String
    let color: Color
    let isEnabled: Bool
    let feedbackType: FeedbackEventType?
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            if isEnabled {
                // Trigger haptic feedback if specified
                if let feedbackType = feedbackType {
                    HapticManager.shared.provideFeedback(for: feedbackType, intensity: 1)
                }
                action()
            }
        }) {
            VStack(spacing: 6) {
                ZStack {
                    Circle()
                        .fill(isEnabled ? color : Color.gray)
                        .frame(width: 50, height: 50)
                        .shadow(color: isEnabled ? color.opacity(0.3) : .clear, radius: isPressed ? 8 : 4)
                        .scaleEffect(isPressed ? 0.95 : 1.0)
                    
                    Image(systemName: icon)
                        .font(.title2)
                        .foregroundColor(.white)
                }
                
                Text(label)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(isEnabled ? .white : .gray)
            }
        }
        .disabled(!isEnabled)
        .scaleEffect(isEnabled ? 1.0 : 0.9)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isEnabled)
        .onLongPressGesture(minimumDuration: 0) { _ in
            withAnimation(.easeInOut(duration: 0.1)) {
                isPressed = true
            }
        } onPressingChanged: { pressing in
            withAnimation(.easeInOut(duration: 0.1)) {
                isPressed = pressing
            }
        }
    }
}

// MARK: - Enhanced Stat Card

struct EnhancedStatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    let progress: Double
    
    @State private var animatedProgress: Double = 0
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
            
            Text(value)
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.white.opacity(0.8))
            
            // Circular progress indicator
            ZStack {
                Circle()
                    .stroke(color.opacity(0.3), lineWidth: 3)
                    .frame(width: 30, height: 30)
                
                Circle()
                    .trim(from: 0, to: animatedProgress)
                    .stroke(color, lineWidth: 3)
                    .frame(width: 30, height: 30)
                    .rotationEffect(.degrees(-90))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color.black.opacity(0.2))
        .cornerRadius(12)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0)) {
                animatedProgress = progress
            }
        }
        .onChange(of: progress) { _, newValue in
            withAnimation(.easeInOut(duration: 0.5)) {
                animatedProgress = newValue
            }
        }
    }
}

// MARK: - Trick Badge

struct TrickBadge: View {
    let trick: TrickType
    let action: () -> Void
    
    @State private var isAnimating = false
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: "star.fill")
                    .font(.caption)
                    .foregroundColor(.yellow)
                    .scaleEffect(isAnimating ? 1.2 : 1.0)
                    .animation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true), value: isAnimating)
                
                Text(trick.displayName)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color.purple.opacity(0.3))
            .cornerRadius(8)
        }
        .onAppear {
            isAnimating = true
        }
    }
}

// MARK: - Enhanced Quick Action Card

struct QuickActionCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let progress: Double?
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                HStack {
                    Image(systemName: icon)
                        .font(.title2)
                        .foregroundColor(color)
                        .frame(width: 24, height: 24)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.8))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                
                if let progress = progress {
                    ProgressView(value: min(progress, 1.0))
                        .progressViewStyle(LinearProgressViewStyle(tint: progress > 1.0 ? .red : color))
                        .scaleEffect(x: 1, y: 0.5)
                }
            }
            .padding()
            .background(Color.black.opacity(0.2))
            .cornerRadius(12)
        }
    }
}

// MARK: - Enhanced Mission Card

struct EnhancedMissionCard: View {
    let mission: Mission
    @EnvironmentObject var rewardsViewModel: RewardsViewModel
    
    var body: some View {
        HStack(spacing: 12) {
            // Mission icon with animated background
            ZStack {
                Circle()
                    .fill(Color.blue.opacity(0.2))
                    .frame(width: 40, height: 40)
                
                Image(systemName: mission.type.iconName)
                    .font(.title3)
                    .foregroundColor(.blue)
            }
            
            // Mission info
            VStack(alignment: .leading, spacing: 4) {
                Text(mission.title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .lineLimit(1)
                
                Text(mission.description)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.8))
                    .lineLimit(2)
                
                // Progress bar
                ProgressView(value: mission.progressPercentage)
                    .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                    .scaleEffect(x: 1, y: 0.6)
            }
            
            Spacer()
            
            // Reward display
            VStack(alignment: .trailing, spacing: 2) {
                HStack(spacing: 4) {
                    Image(systemName: "heart.fill")
                        .font(.caption2)
                        .foregroundColor(.orange)
                    
                    Text("\(mission.kibbleReward)")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }
                
                // Completion status
                if mission.isCompleted {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.green)
                } else {
                    Text("\(Int(mission.progressPercentage * 100))%")
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.7))
                }
            }
        }
        .padding()
        .background(Color.black.opacity(0.2))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(mission.isCompleted ? Color.green : Color.clear, lineWidth: 1)
        )
    }
}

// MARK: - Enhanced Puppy Stats Sheet

struct EnhancedPuppyStatsSheet: View {
    @EnvironmentObject var puppyViewModel: PuppyViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Puppy overview
                    puppyOverviewSection
                    
                    // Detailed stats
                    detailedStatsSection
                    
                    // Activity history
                    activityHistorySection
                    
                    // Achievements
                    achievementsSection
                }
                .padding()
            }
            .navigationTitle("Puppy Stats")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private var puppyOverviewSection: some View {
        VStack(spacing: 16) {
            // Main puppy display
            ZStack {
                Circle()
                    .fill(Color.emotionGradient(for: puppyViewModel.puppyState.emotion))
                    .frame(width: 120, height: 120)
                
                EnhancedPuppyAnimationView(
                    emotion: puppyViewModel.puppyState.emotion,
                    animationType: .idle,
                    tempo: .normal,
                    isPlaying: .constant(true)
                )
                .frame(width: 100, height: 100)
            }
            
            VStack(spacing: 4) {
                Text(puppyViewModel.puppyState.emotion.displayName)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Text(puppyViewModel.puppyState.emotion.description)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(16)
    }
    
    private var detailedStatsSection: some View {
        VStack(spacing: 16) {
            Text("Detailed Statistics")
                .font(.headline)
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                StatDetailCard(title: "Happiness", value: puppyViewModel.puppyState.happiness, color: .green)
                StatDetailCard(title: "Energy", value: puppyViewModel.puppyState.energy, color: .yellow)
                StatDetailCard(title: "Health", value: puppyViewModel.puppyState.health, color: .red)
                StatDetailCard(title: "Trust", value: puppyViewModel.puppyState.trust, color: .blue)
                StatDetailCard(title: "Attention Needed", value: puppyViewModel.puppyState.attention, color: .purple)
                StatDetailCard(title: "Playfulness", value: puppyViewModel.puppyState.playfulness, color: .orange)
            }
        }
    }
    
    private var activityHistorySection: some View {
        VStack(spacing: 16) {
            Text("Recent Activity")
                .font(.headline)
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(spacing: 8) {
                if let lastFed = puppyViewModel.puppyState.lastFed {
                    ActivityRow(icon: "heart.fill", title: "Last Fed", time: lastFed, color: .green)
                }
                
                if let lastPlayed = puppyViewModel.puppyState.lastPlayed {
                    ActivityRow(icon: "tennisball.fill", title: "Last Played", time: lastPlayed, color: .blue)
                }
                
                ActivityRow(icon: "flame.fill", title: "Current Streak", value: "\(puppyViewModel.puppyState.streakCount) days", color: .orange)
                ActivityRow(icon: "gamecontroller.fill", title: "Chew Toys", value: "\(puppyViewModel.puppyState.availableChewToys)", color: .purple)
            }
        }
    }
    
    private var achievementsSection: some View {
        VStack(spacing: 16) {
            Text("Achievements")
                .font(.headline)
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            if puppyViewModel.puppyState.achievementsUnlocked.isEmpty {
                Text("No achievements unlocked yet. Keep taking care of your puppy!")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding()
            } else {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                    ForEach(Array(puppyViewModel.puppyState.achievementsUnlocked), id: \.self) { achievement in
                        AchievementCard(achievement: achievement)
                    }
                }
            }
        }
    }
}

// MARK: - Supporting Detail Views

struct StatDetailCard: View {
    let title: String
    let value: Double
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text("\(Int(value))%")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            ProgressView(value: value / 100.0)
                .progressViewStyle(LinearProgressViewStyle(tint: color))
                .scaleEffect(x: 1, y: 0.5)
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
}

struct ActivityRow: View {
    let icon: String
    let title: String
    var time: Date?
    var value: String?
    let color: Color
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
                .frame(width: 24)
            
            Text(title)
                .font(.body)
                .foregroundColor(.primary)
            
            Spacer()
            
            if let time = time {
                Text(timeAgoString(from: time))
                    .font(.caption)
                    .foregroundColor(.secondary)
            } else if let value = value {
                Text(value)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(color)
            }
        }
        .padding(.vertical, 4)
    }
    
    private func timeAgoString(from date: Date) -> String {
        let interval = Date().timeIntervalSince(date)
        let hours = Int(interval) / 3600
        let minutes = (Int(interval) % 3600) / 60
        
        if hours > 0 {
            return "\(hours)h ago"
        } else if minutes > 0 {
            return "\(minutes)m ago"
        } else {
            return "Just now"
        }
    }
}

struct AchievementCard: View {
    let achievement: Achievement
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: achievement.icon)
                .font(.title2)
                .foregroundColor(.yellow)
            
            Text(achievement.displayName)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .background(Color.yellow.opacity(0.1))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.yellow.opacity(0.3), lineWidth: 1)
        )
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 20) {
        BrainRotAllowanceBar(used: 3600, total: 7200, chewToys: 3)
        
        HStack {
            EnhancedInteractionButton(
                icon: "heart.fill",
                label: "Feed",
                color: .green,
                isEnabled: true,
                feedbackType: .kibbleDrop
            ) {}
            
            EnhancedStatCard(
                title: "Happiness",
                value: "85%",
                icon: "face.smiling.fill",
                color: .green,
                progress: 0.85
            )
        }
        
        Spacer()
    }
    .padding()
    .background(Color.black)
}