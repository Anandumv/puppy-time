import SwiftUI

/// Streak rewards system with trick animations for 3+ day streaks
struct StreakRewardsSystem: View {
    @ObservedObject var streakManager: StreakManager
    @State private var showingTrickSelection = false
    @State private var selectedTrick: TrickType?
    @State private var showingCelebration = false
    @State private var showingAchievement = false
    @State private var newAchievement: Achievement?
    
    var body: some View {
        ZStack {
            // Main streak display
            VStack(spacing: 24) {
                streakHeader
                streakProgress
                availableTricks
                streakBenefits
            }
            .padding()
            
            // Overlay celebrations
            if showingCelebration {
                StreakCelebrationOverlay(
                    streakCount: streakManager.currentStreak,
                    newTrick: selectedTrick,
                    onDismiss: {
                        showingCelebration = false
                    }
                )
                .transition(.scale.combined(with: .opacity))
            }
            
            if showingAchievement, let achievement = newAchievement {
                AchievementUnlockedOverlay(
                    achievement: achievement,
                    onDismiss: {
                        showingAchievement = false
                        newAchievement = nil
                    }
                )
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .onReceive(streakManager.$currentStreak) { streak in
            handleStreakUpdate(streak)
        }
        .onReceive(streakManager.$newAchievements) { achievements in
            handleNewAchievements(achievements)
        }
        .sheet(isPresented: $showingTrickSelection) {
            TrickSelectionSheet(
                availableTricks: streakManager.availableTricks,
                masteredTricks: streakManager.masteredTricks,
                onTrickSelected: { trick in
                    selectedTrick = trick
                    streakManager.learnTrick(trick)
                    showingTrickSelection = false
                    triggerTrickCelebration()
                }
            )
        }
    }
    
    // MARK: - Streak Header
    
    private var streakHeader: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "flame.fill")
                    .font(.largeTitle)
                    .foregroundColor(.orange)
                    .scaleEffect(streakManager.currentStreak > 0 ? 1.2 : 1.0)
                    .animation(.spring(response: 0.6, dampingFraction: 0.7), value: streakManager.currentStreak)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Current Streak")
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text("\(streakManager.currentStreak) Days")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.orange)
                }
                
                Spacer()
            }
            
            if streakManager.currentStreak > 0 {
                Text(getStreakMessage())
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.leading)
            }
        }
        .padding()
        .background(Color.orange.opacity(0.1))
        .cornerRadius(16)
    }
    
    // MARK: - Streak Progress
    
    private var streakProgress: some View {
        VStack(spacing: 16) {
            Text("Progress to Next Reward")
                .font(.headline)
                .foregroundColor(.primary)
            
            HStack(spacing: 8) {
                ForEach(0..<7, id: \.self) { index in
                    Circle()
                        .fill(index < streakManager.currentStreak ? Color.green : Color.gray.opacity(0.3))
                        .frame(width: 30, height: 30)
                        .overlay(
                            Text("\(index + 1)")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundColor(index < streakManager.currentStreak ? .white : .gray)
                        )
                        .scaleEffect(index < streakManager.currentStreak ? 1.1 : 1.0)
                        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: streakManager.currentStreak)
                }
            }
            
            // Milestone indicators
            HStack {
                MilestoneIndicator(
                    day: 3,
                    label: "First Trick",
                    achieved: streakManager.currentStreak >= 3,
                    icon: "star.fill"
                )
                
                Spacer()
                
                MilestoneIndicator(
                    day: 7,
                    label: "Trick Master",
                    achieved: streakManager.currentStreak >= 7,
                    icon: "crown.fill"
                )
            }
            .padding(.horizontal)
        }
        .padding()
        .background(Color.blue.opacity(0.05))
        .cornerRadius(16)
    }
    
    // MARK: - Available Tricks
    
    private var availableTricks: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Available Tricks")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                if canLearnNewTrick() {
                    Button("Learn New Trick") {
                        showingTrickSelection = true
                    }
                    .font(.subheadline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.purple)
                    .cornerRadius(20)
                }
            }
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 12) {
                ForEach(Array(streakManager.masteredTricks), id: \.self) { trick in
                    TrickCard(
                        trick: trick,
                        isUnlocked: true,
                        onPerform: {
                            performTrick(trick)
                        }
                    )
                }
                
                ForEach(getUpcomingTricks(), id: \.self) { trick in
                    TrickCard(
                        trick: trick,
                        isUnlocked: false,
                        onPerform: nil
                    )
                }
            }
        }
        .padding()
        .background(Color.purple.opacity(0.05))
        .cornerRadius(16)
    }
    
    // MARK: - Streak Benefits
    
    private var streakBenefits: some View {
        VStack(spacing: 16) {
            Text("Streak Benefits")
                .font(.headline)
                .foregroundColor(.primary)
            
            VStack(spacing: 12) {
                BenefitRow(
                    icon: "heart.fill",
                    title: "Daily Kibble Bonus",
                    value: "+\(streakManager.dailyKibbleBonus)",
                    color: .red
                )
                
                BenefitRow(
                    icon: "gamecontroller.fill",
                    title: "Chew Toys Earned",
                    value: "\(streakManager.totalChewToysEarned)",
                    color: .blue
                )
                
                BenefitRow(
                    icon: "star.fill",
                    title: "Tricks Mastered",
                    value: "\(streakManager.masteredTricks.count)",
                    color: .yellow
                )
                
                BenefitRow(
                    icon: "trophy.fill",
                    title: "Achievements",
                    value: "\(streakManager.achievementsCount)",
                    color: .orange
                )
            }
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(16)
    }
    
    // MARK: - Helper Methods
    
    private func canLearnNewTrick() -> Bool {
        return streakManager.currentStreak >= 3 && 
               streakManager.masteredTricks.count < TrickType.allCases.count
    }
    
    private func getUpcomingTricks() -> [TrickType] {
        let mastered = streakManager.masteredTricks
        return TrickType.allCases.filter { !mastered.contains($0) }.prefix(3).map { $0 }
    }
    
    private func getStreakMessage() -> String {
        switch streakManager.currentStreak {
        case 1:
            return "Great start! Keep going to unlock your first trick!"
        case 2:
            return "You're on fire! One more day to unlock trick training!"
        case 3..<7:
            return "Amazing streak! You can now learn tricks and earn bonus rewards!"
        case 7..<14:
            return "Incredible dedication! You're a true digital wellness champion!"
        case 14..<30:
            return "Legendary streak! Your puppy is in awe of your consistency!"
        default:
            return "You're unstoppable! Your puppy has never been happier!"
        }
    }
    
    private func handleStreakUpdate(_ streak: Int) {
        // Check for milestone celebrations
        if streak == 3 || streak == 7 || streak % 7 == 0 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                showingCelebration = true
            }
        }
    }
    
    private func handleNewAchievements(_ achievements: [Achievement]) {
        if let achievement = achievements.first {
            newAchievement = achievement
            showingAchievement = true
        }
    }
    
    private func performTrick(_ trick: TrickType) {
        selectedTrick = trick
        triggerTrickCelebration()
    }
    
    private func triggerTrickCelebration() {
        withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
            showingCelebration = true
        }
        
        // Provide haptic feedback
        HapticManager.shared.provideFeedback(for: .celebration, intensity: 3)
    }
}

// MARK: - Supporting Views

struct MilestoneIndicator: View {
    let day: Int
    let label: String
    let achieved: Bool
    let icon: String
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(achieved ? .green : .gray)
            
            Text("Day \(day)")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(achieved ? .green : .gray)
            
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
    }
}

struct TrickCard: View {
    let trick: TrickType
    let isUnlocked: Bool
    let onPerform: (() -> Void)?
    
    var body: some View {
        Button(action: {
            if isUnlocked {
                onPerform?()
            }
        }) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(isUnlocked ? Color.purple.opacity(0.2) : Color.gray.opacity(0.1))
                        .frame(width: 50, height: 50)
                    
                    if isUnlocked {
                        // Animated puppy performing trick
                        EnhancedPuppyAnimationView(
                            emotion: .playful,
                            animationType: .trick(trick),
                            tempo: .victory,
                            isPlaying: .constant(true)
                        )
                        .frame(width: 40, height: 40)
                    } else {
                        Image(systemName: "lock.fill")
                            .font(.title3)
                            .foregroundColor(.gray)
                    }
                }
                
                Text(trick.displayName)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(isUnlocked ? .primary : .gray)
                    .multilineTextAlignment(.center)
                
                if !isUnlocked {
                    Text("Streak \(trick.difficulty * 3)")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            .padding(8)
            .background(isUnlocked ? Color.clear : Color.gray.opacity(0.05))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isUnlocked ? Color.purple.opacity(0.3) : Color.gray.opacity(0.2), lineWidth: 1)
            )
        }
        .disabled(!isUnlocked)
    }
}

struct BenefitRow: View {
    let icon: String
    let title: String
    let value: String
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
            
            Text(value)
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(color)
        }
        .padding(.vertical, 4)
    }
}

struct StreakCelebrationOverlay: View {
    let streakCount: Int
    let newTrick: TrickType?
    let onDismiss: () -> Void
    
    @State private var showingFireworks = false
    @State private var showingPuppy = false
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.8)
                .ignoresSafeArea()
                .onTapGesture {
                    onDismiss()
                }
            
            VStack(spacing: 24) {
                // Celebration title
                VStack(spacing: 8) {
                    Text("🎉 Streak Milestone! 🎉")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("\(streakCount) Days Strong!")
                        .font(.title2)
                        .foregroundColor(.orange)
                }
                
                // Animated puppy
                if showingPuppy {
                    ZStack {
                        Circle()
                            .fill(Color.orange.opacity(0.3))
                            .frame(width: 150, height: 150)
                        
                        if let trick = newTrick {
                            EnhancedPuppyAnimationView(
                                emotion: .playful,
                                animationType: .trick(trick),
                                tempo: .victory,
                                isPlaying: .constant(true)
                            )
                            .frame(width: 120, height: 120)
                        } else {
                            EnhancedPuppyAnimationView(
                                emotion: .playful,
                                animationType: .reaction(.celebration),
                                tempo: .victory,
                                isPlaying: .constant(true)
                            )
                            .frame(width: 120, height: 120)
                        }
                    }
                    .transition(.scale.combined(with: .opacity))
                }
                
                // Reward information
                if let trick = newTrick {
                    VStack(spacing: 8) {
                        Text("New Trick Learned!")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        Text(trick.displayName)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.purple)
                    }
                    .padding()
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(12)
                }
                
                // Dismiss button
                Button("Continue") {
                    onDismiss()
                }
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(Color.orange)
                .cornerRadius(25)
            }
            .padding()
            
            // Fireworks effect
            if showingFireworks {
                FireworksView()
            }
        }
        .onAppear {
            startCelebrationSequence()
        }
    }
    
    private func startCelebrationSequence() {
        withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
            showingPuppy = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            showingFireworks = true
        }
    }
}

struct AchievementUnlockedOverlay: View {
    let achievement: Achievement
    let onDismiss: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: achievement.icon)
                    .font(.title)
                    .foregroundColor(.yellow)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Achievement Unlocked!")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    Text(achievement.displayName)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Button(action: onDismiss) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.gray)
                }
            }
            
            Text(achievement.description)
                .font(.body)
                .foregroundColor(.primary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .background(Color.yellow.opacity(0.1))
        .cornerRadius(16)
        .padding(.horizontal)
        .shadow(radius: 10)
    }
}

struct TrickSelectionSheet: View {
    let availableTricks: [TrickType]
    let masteredTricks: Set<TrickType>
    let onTrickSelected: (TrickType) -> Void
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Choose a new trick to teach your puppy!")
                    .font(.headline)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                    ForEach(availableTricks.filter { !masteredTricks.contains($0) }, id: \.self) { trick in
                        TrickSelectionCard(trick: trick) {
                            onTrickSelected(trick)
                        }
                    }
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("Learn New Trick")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct TrickSelectionCard: View {
    let trick: TrickType
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color.purple.opacity(0.2))
                        .frame(width: 80, height: 80)
                    
                    EnhancedPuppyAnimationView(
                        emotion: .playful,
                        animationType: .trick(trick),
                        tempo: .normal,
                        isPlaying: .constant(true)
                    )
                    .frame(width: 60, height: 60)
                }
                
                Text(trick.displayName)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text("Difficulty: \(trick.difficulty)/3")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color.white)
            .cornerRadius(16)
            .shadow(radius: 5)
        }
    }
}

struct FireworksView: View {
    @State private var fireworks: [Firework] = []
    
    var body: some View {
        ZStack {
            ForEach(fireworks, id: \.id) { firework in
                Circle()
                    .fill(firework.color)
                    .frame(width: firework.size, height: firework.size)
                    .position(firework.position)
                    .opacity(firework.opacity)
                    .scaleEffect(firework.scale)
            }
        }
        .onAppear {
            startFireworks()
        }
    }
    
    private func startFireworks() {
        for i in 0..<20 {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.1) {
                addFirework()
            }
        }
    }
    
    private func addFirework() {
        let firework = Firework()
        fireworks.append(firework)
        
        withAnimation(.easeOut(duration: 2.0)) {
            if let index = fireworks.firstIndex(where: { $0.id == firework.id }) {
                fireworks[index].scale = 3.0
                fireworks[index].opacity = 0.0
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            fireworks.removeAll { $0.id == firework.id }
        }
    }
}

struct Firework {
    let id = UUID()
    var position: CGPoint = CGPoint(x: CGFloat.random(in: 50...350), y: CGFloat.random(in: 100...400))
    var color: Color = [Color.red, Color.blue, Color.green, Color.yellow, Color.purple, Color.orange].randomElement() ?? .yellow
    var size: CGFloat = CGFloat.random(in: 4...8)
    var opacity: Double = 1.0
    var scale: CGFloat = 1.0
}

// MARK: - Streak Manager

class StreakManager: ObservableObject {
    @Published var currentStreak: Int = 0
    @Published var masteredTricks: Set<TrickType> = []
    @Published var dailyKibbleBonus: Int = 0
    @Published var totalChewToysEarned: Int = 0
    @Published var achievementsCount: Int = 0
    @Published var newAchievements: [Achievement] = []
    
    var availableTricks: [TrickType] {
        let streakBasedTricks = TrickType.allCases.filter { trick in
            currentStreak >= trick.difficulty * 3
        }
        return streakBasedTricks
    }
    
    func updateStreak(_ streak: Int) {
        currentStreak = streak
        dailyKibbleBonus = min(streak * 5, 50) // Cap at 50 bonus kibble
        
        // Check for streak-based achievements
        checkStreakAchievements()
    }
    
    func learnTrick(_ trick: TrickType) {
        masteredTricks.insert(trick)
        
        // Check for trick-based achievements
        if masteredTricks.count >= 3 && !newAchievements.contains(.trickMaster) {
            newAchievements.append(.trickMaster)
            achievementsCount += 1
        }
    }
    
    private func checkStreakAchievements() {
        var newAchievement: Achievement?
        
        switch currentStreak {
        case 3:
            newAchievement = .firstStreak
        case 7:
            newAchievement = .weekStreak
        case 30:
            newAchievement = .monthStreak
        default:
            break
        }
        
        if let achievement = newAchievement, !newAchievements.contains(achievement) {
            newAchievements.append(achievement)
            achievementsCount += 1
        }
    }
}

// MARK: - Preview

#Preview {
    StreakRewardsSystem(streakManager: StreakManager())
}