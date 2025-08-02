import SwiftUI

struct HomeView: View {
    @EnvironmentObject var puppyViewModel: PuppyViewModel
    @EnvironmentObject var rewardsViewModel: RewardsViewModel
    @StateObject private var feedbackManager = FeedbackManager()
    @StateObject private var streakManager = StreakManager()
    @State private var showingPuppyStats = false
    @State private var showingInteractionMenu = false
    @State private var showingEndOfDayRecap = false
    @State private var selectedInteraction: InteractionType?
    @State private var dayRecapData: DayRecapData?
    
    var body: some View {
        NavigationView {
            ZStack {
                // Enhanced parallax background with time-based hue shifting
                ParallaxSceneView(
                    emotion: puppyViewModel.puppyState.emotion,
                    animationType: puppyViewModel.puppyState.currentAnimationType,
                    tempo: puppyViewModel.puppyState.animationTempo
                )
                .ignoresSafeArea()
                
                // Real-time feedback system overlay
                RealTimeFeedbackSystem(feedbackManager: feedbackManager)
                    .allowsHitTesting(false)
                
                // Single scroll content (Brainrot-style)
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Enhanced header with allowance display
                        enhancedHeaderSection
                        
                        // Main puppy interaction area with parallax scene
                        enhancedPuppySection
                        
                        // Enhanced stats with new metrics
                        enhancedStatsSection
                        
                        // Streak rewards section
                        if streakManager.currentStreak > 0 {
                            streakSection
                        }
                        
                        // Quick actions with real-time feedback
                        enhancedQuickActionsSection
                        
                        // Missions preview with improved UI
                        enhancedMissionsSection
                        
                        Spacer(minLength: 120)
                    }
                    .padding(.horizontal)
                }
            }
            .navigationTitle("PuppyTime")
            .navigationBarTitleDisplayMode(.large)
            .refreshable {
                Task {
                    await puppyViewModel.loadPuppyState()
                    await rewardsViewModel.refreshData()
                    updateStreakManager()
                }
            }
            .sheet(isPresented: $showingPuppyStats) {
                EnhancedPuppyStatsSheet()
                    .environmentObject(puppyViewModel)
            }
            .sheet(isPresented: $showingInteractionMenu) {
                InteractionMenuSheet(selectedInteraction: $selectedInteraction)
                    .environmentObject(puppyViewModel)
            }
            .sheet(isPresented: $showingEndOfDayRecap) {
                if let recapData = dayRecapData {
                    EndOfDayRecap(dayData: recapData, isPresented: $showingEndOfDayRecap)
                }
            }
            .onAppear {
                updateStreakManager()
                checkForEndOfDayRecap()
            }
            .onReceive(puppyViewModel.$puppyState) { puppyState in
                handlePuppyStateChange(puppyState)
            }
        }
    }
    
    // MARK: - Enhanced Header Section
    
    private var enhancedHeaderSection: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Welcome back!")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                    
                    Text("Your puppy is \(puppyViewModel.puppyState.emotion.displayName.lowercased())")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.8))
                }
                
                Spacer()
                
                // Enhanced kibble balance with allowance info
                VStack(alignment: .trailing, spacing: 4) {
                    HStack(spacing: 6) {
                        Image(systemName: "heart.fill")
                            .foregroundColor(.red)
                            .font(.caption)
                        
                        Text("\(rewardsViewModel.kibbleBalance.currentBalance)")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    }
                    
                    Text("Kibble")
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.7))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.black.opacity(0.2))
                .cornerRadius(20)
            }
            
            // Brain rot allowance display
            BrainRotAllowanceBar(
                used: puppyViewModel.puppyState.usedAllowance,
                total: puppyViewModel.puppyState.brainRotAllowance,
                chewToys: puppyViewModel.puppyState.availableChewToys
            )
        }
    }
    
    // MARK: - Enhanced Puppy Section
    
    private var enhancedPuppySection: some View {
        VStack(spacing: 16) {
            // Puppy interaction area with enhanced parallax scene
            ZStack {
                // Enhanced parallax scene as background
                ParallaxSceneView(
                    emotion: puppyViewModel.puppyState.emotion,
                    animationType: puppyViewModel.puppyState.currentAnimationType,
                    tempo: puppyViewModel.puppyState.animationTempo
                )
                .frame(height: 300)
                .clipped()
                
                // Floating interaction buttons with enhanced positioning
                VStack {
                    Spacer()
                    
                    // Enhanced interaction buttons with screen-time integration
                    HStack(spacing: 20) {
                        // Feed button with kibble drop feedback
                        EnhancedInteractionButton(
                            icon: "heart.fill",
                            label: "Feed",
                            color: .green,
                            isEnabled: canFeedPuppy(),
                            feedbackType: .kibbleDrop
                        ) {
                            Task {
                                await puppyViewModel.feedPuppy()
                                feedbackManager.triggerEvent(.kibbleDrop, intensity: 2)
                                
                                // Update allowance indicator
                                updateAllowanceIndicator()
                            }
                        }
                        
                        // Play button with celebration feedback
                        EnhancedInteractionButton(
                            icon: "tennisball.fill",
                            label: "Play",
                            color: .blue,
                            isEnabled: canPlayWithPuppy(),
                            feedbackType: .celebration
                        ) {
                            Task {
                                await puppyViewModel.playWithPuppy()
                                feedbackManager.triggerEvent(.celebration, intensity: 3)
                                
                                // Update allowance indicator
                                updateAllowanceIndicator()
                            }
                        }
                        
                        // Trick button with streak integration
                        EnhancedInteractionButton(
                            icon: "star.fill",
                            label: "Trick",
                            color: .purple,
                            isEnabled: canPerformTrick(),
                            feedbackType: .celebration
                        ) {
                            performRandomTrick()
                        }
                        
                        // Stats button
                        EnhancedInteractionButton(
                            icon: "chart.bar.fill",
                            label: "Stats",
                            color: .orange,
                            isEnabled: true,
                            feedbackType: nil
                        ) {
                            showingPuppyStats = true
                        }
                    }
                    .padding(.bottom, 30)
                }
            }
            
            // Enhanced puppy message with emotion-based styling
            if !puppyViewModel.puppyMessage.isEmpty {
                Text(puppyViewModel.puppyMessage)
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.black.opacity(0.4))
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(Color.emotionColor(for: puppyViewModel.puppyState.emotion).opacity(0.3), lineWidth: 1)
                            )
                    )
                    .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
            }
        }
    }
    
    // MARK: - Enhanced Stats Section
    
    private var enhancedStatsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Puppy Wellness")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Spacer()
                
                // Screen time impact indicator
                ScreenTimeImpactIndicator(impact: puppyViewModel.puppyState.screenTimeImpact)
            }
            
            // Primary stats with enhanced animations
            HStack(spacing: 12) {
                EnhancedStatCard(
                    title: "Happiness",
                    value: "\(Int(puppyViewModel.puppyState.happiness))%",
                    icon: "face.smiling.fill",
                    color: .green,
                    progress: puppyViewModel.puppyState.happiness / 100.0
                )
                
                EnhancedStatCard(
                    title: "Energy",
                    value: "\(Int(puppyViewModel.puppyState.energy))%",
                    icon: "bolt.fill",
                    color: .yellow,
                    progress: puppyViewModel.puppyState.energy / 100.0
                )
                
                EnhancedStatCard(
                    title: "Health",
                    value: "\(Int(puppyViewModel.puppyState.health))%",
                    icon: "heart.fill",
                    color: .red,
                    progress: puppyViewModel.puppyState.health / 100.0
                )
            }
            
            // Secondary stats with screen-time integration
            HStack(spacing: 12) {
                EnhancedStatCard(
                    title: "Trust",
                    value: "\(Int(puppyViewModel.puppyState.trust))%",
                    icon: "person.fill",
                    color: .blue,
                    progress: puppyViewModel.puppyState.trust / 100.0
                )
                
                EnhancedStatCard(
                    title: "Attention",
                    value: "\(Int(puppyViewModel.puppyState.attention))%",
                    icon: "eye.fill",
                    color: .purple,
                    progress: puppyViewModel.puppyState.attention / 100.0
                )
                
                EnhancedStatCard(
                    title: "Playful",
                    value: "\(Int(puppyViewModel.puppyState.playfulness))%",
                    icon: "gamecontroller.fill",
                    color: .orange,
                    progress: puppyViewModel.puppyState.playfulness / 100.0
                )
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.black.opacity(0.3))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        )
        .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
    }
    
    // MARK: - Streak Section
    
    private var streakSection: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "flame.fill")
                    .font(.title2)
                    .foregroundColor(.orange)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Current Streak")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                    
                    Text("\(streakManager.currentStreak) days strong!")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                }
                
                Spacer()
                
                NavigationLink(destination: StreakRewardsSystem(streakManager: streakManager)) {
                    Text("View All")
                        .font(.caption)
                        .foregroundColor(.orange)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.orange.opacity(0.2))
                        .cornerRadius(12)
                }
            }
            
            // Quick trick display
            if !streakManager.masteredTricks.isEmpty {
                LazyHGrid(rows: [GridItem(.flexible())], spacing: 8) {
                    ForEach(Array(streakManager.masteredTricks.prefix(3)), id: \.self) { trick in
                        TrickBadge(trick: trick) {
                            performTrick(trick)
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color.orange.opacity(0.1))
        .cornerRadius(20)
    }
    
    // MARK: - Enhanced Quick Actions
    
    private var enhancedQuickActionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Quick Actions")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Spacer()
                
                // Daily progress indicator
                DailyProgressIndicator(
                    used: puppyViewModel.puppyState.usedAllowance,
                    total: puppyViewModel.puppyState.brainRotAllowance
                )
            }
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                QuickActionCard(
                    title: "Screen Time",
                    subtitle: "\(formatTime(puppyViewModel.puppyState.usedAllowance)) / \(formatTime(puppyViewModel.puppyState.brainRotAllowance))",
                    icon: "iphone",
                    color: .blue,
                    progress: puppyViewModel.puppyState.usedAllowance / puppyViewModel.puppyState.brainRotAllowance
                ) {
                    // Navigate to screen time detail
                    feedbackManager.triggerEvent(.celebration, intensity: 1)
                }
                
                QuickActionCard(
                    title: "Rewards",
                    subtitle: "\(rewardsViewModel.kibbleBalance.currentBalance) Kibble",
                    icon: "gift.fill",
                    color: .purple,
                    progress: nil
                ) {
                    // Navigate to rewards view
                    feedbackManager.triggerEvent(.celebration, intensity: 1)
                }
                
                QuickActionCard(
                    title: "End Day",
                    subtitle: "View Recap",
                    icon: "moon.fill",
                    color: .indigo,
                    progress: nil
                ) {
                    showEndOfDayRecap()
                    feedbackManager.triggerEvent(.celebration, intensity: 2)
                }
                
                QuickActionCard(
                    title: "Achievements",
                    subtitle: "\(puppyViewModel.puppyState.achievementsUnlocked.count) Unlocked",
                    icon: "trophy.fill",
                    color: .yellow,
                    progress: nil
                ) {
                    // Navigate to achievements
                    feedbackManager.triggerEvent(.celebration, intensity: 1)
                }
            }
        }
    }
    
    // MARK: - Enhanced Missions Section
    
    private var enhancedMissionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Today's Missions")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Spacer()
                
                // Mission completion indicator
                MissionCompletionIndicator(
                    completed: rewardsViewModel.activeMissions.filter { $0.isCompleted }.count,
                    total: rewardsViewModel.activeMissions.count
                )
                
                NavigationLink("View All") {
                    // Navigate to missions view
                }
                .font(.caption)
                .foregroundColor(.blue)
                .padding(.leading, 8)
            }
            
            LazyVStack(spacing: 12) {
                ForEach(rewardsViewModel.activeMissions.prefix(3)) { mission in
                    EnhancedMissionCard(mission: mission)
                        .environmentObject(rewardsViewModel)
                        .onTapGesture {
                            // Handle mission tap
                            feedbackManager.triggerEvent(.celebration, intensity: 1)
                        }
                }
            }
        }
    }
    
    // MARK: - Original Header Section
    
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Welcome back!")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.textPrimary)
                
                Text("Your puppy is \(puppyViewModel.puppyState.emotion.displayName.lowercased())")
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }
            
            Spacer()
            
            // Kibble balance
            HStack(spacing: 6) {
                Image(systemName: "heart.fill")
                    .foregroundColor(.primaryOrange)
                    .font(.caption)
                
                Text("\(rewardsViewModel.kibbleBalance.currentBalance)")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.textPrimary)
                
                Text("Kibble")
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.backgroundCard)
            .cornerRadius(20)
            .cardShadow()
        }
    }
    
    // MARK: - Puppy Section
    
    private var puppySection: some View {
        VStack(spacing: 16) {
            // Puppy container
            ZStack {
                // Background with emotion color
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color.emotionGradient(for: puppyViewModel.puppyState.emotion))
                    .frame(height: 300)
                
                // Puppy animation view
                PuppyAnimationView(
                    emotion: puppyViewModel.puppyState.emotion,
                    isAnimating: puppyViewModel.isAnimating,
                    animationName: puppyViewModel.currentAnimation
                )
                .scaleEffect(puppyViewModel.isAnimating ? 1.1 : 1.0)
                .animation(.easeInOut(duration: 0.3), value: puppyViewModel.isAnimating)
                
                // Interaction buttons overlay
                VStack {
                    Spacer()
                    
                    HStack(spacing: 20) {
                        // Feed button
                        InteractionButton(
                            icon: "heart.fill",
                            label: "Feed",
                            color: .primaryGreen,
                            isEnabled: canFeedPuppy()
                        ) {
                            Task {
                                await puppyViewModel.feedPuppy()
                            }
                        }
                        
                        // Play button
                        InteractionButton(
                            icon: "tennisball.fill",
                            label: "Play",
                            color: .primaryBlue,
                            isEnabled: canPlayWithPuppy()
                        ) {
                            Task {
                                await puppyViewModel.playWithPuppy()
                            }
                        }
                        
                        // Stats button
                        InteractionButton(
                            icon: "chart.bar.fill",
                            label: "Stats",
                            color: .primaryPurple,
                            isEnabled: true
                        ) {
                            showingPuppyStats = true
                        }
                    }
                    .padding(.bottom, 20)
                }
            }
            .cardShadow()
            
            // Puppy message
            if !puppyViewModel.puppyMessage.isEmpty {
                Text(puppyViewModel.puppyMessage)
                    .font(.body)
                    .foregroundColor(.textPrimary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color.backgroundCard)
                    .cornerRadius(16)
                    .cardShadow()
            }
        }
    }
    
    // MARK: - Stats Section
    
    private var statsSection: some View {
        HStack(spacing: 12) {
            // Happiness
            StatCard(
                title: "Happiness",
                value: "\(Int(puppyViewModel.puppyState.happiness))%",
                icon: "face.smiling.fill",
                color: .success,
                progress: puppyViewModel.puppyState.happiness / 100.0
            )
            
            // Energy
            StatCard(
                title: "Energy",
                value: "\(Int(puppyViewModel.puppyState.energy))%",
                icon: "bolt.fill",
                color: .warning,
                progress: puppyViewModel.puppyState.energy / 100.0
            )
            
            // Health
            StatCard(
                title: "Health",
                value: "\(Int(puppyViewModel.puppyState.health))%",
                icon: "heart.fill",
                color: .error,
                progress: puppyViewModel.puppyState.health / 100.0
            )
        }
    }
    
    // MARK: - Quick Actions Section
    
    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Actions")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.textPrimary)
            
            HStack(spacing: 12) {
                QuickActionCard(
                    title: "Check Screen Time",
                    icon: "iphone",
                    color: .info
                ) {
                    // Navigate to screen time view
                }
                
                QuickActionCard(
                    title: "View Rewards",
                    icon: "gift.fill",
                    color: .primaryOrange
                ) {
                    // Navigate to rewards view
                }
            }
        }
    }
    
    // MARK: - Missions Preview Section
    
    private var missionsPreviewSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Today's Missions")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.textPrimary)
                
                Spacer()
                
                NavigationLink("View All") {
                    // Navigate to rewards view
                }
                .font(.caption)
                .foregroundColor(.textAccent)
            }
            
            LazyVStack(spacing: 8) {
                ForEach(rewardsViewModel.activeMissions.prefix(3)) { mission in
                    MissionPreviewCard(mission: mission)
                        .environmentObject(rewardsViewModel)
                }
            }
        }
    }
    
    // MARK: - Helper Methods
    
    private func canFeedPuppy() -> Bool {
        return puppyViewModel.puppyState.hunger > 20.0
    }
    
    private func canPlayWithPuppy() -> Bool {
        return puppyViewModel.puppyState.energy > 30.0
    }
    
    private func canPerformTrick() -> Bool {
        return puppyViewModel.puppyState.playfulness > 30.0 && 
               puppyViewModel.puppyState.energy > 20.0 &&
               !streakManager.masteredTricks.isEmpty
    }
    
    private func performRandomTrick() {
        guard let trick = streakManager.masteredTricks.randomElement() else { return }
        performTrick(trick)
    }
    
    private func performTrick(_ trick: TrickType) {
        Task {
            var puppyState = puppyViewModel.puppyState
            puppyState.performTrick(trick)
            puppyViewModel.puppyState = puppyState
            
            feedbackManager.triggerEvent(.celebration, intensity: 4)
        }
    }
    
    private func updateStreakManager() {
        streakManager.updateStreak(puppyViewModel.puppyState.streakCount)
        streakManager.masteredTricks = puppyViewModel.puppyState.tricksMastered
        streakManager.totalChewToysEarned = puppyViewModel.puppyState.availableChewToys
        streakManager.achievementsCount = puppyViewModel.puppyState.achievementsUnlocked.count
    }
    
    private func checkForEndOfDayRecap() {
        // Check if it's end of day (after 9 PM) and recap hasn't been shown
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: Date())
        
        if hour >= 21 && dayRecapData == nil {
            generateDayRecapData()
        }
    }
    
    private func showEndOfDayRecap() {
        generateDayRecapData()
        showingEndOfDayRecap = true
    }
    
    private func generateDayRecapData() {
        let puppyState = puppyViewModel.puppyState
        
        dayRecapData = DayRecapData(
            date: Date(),
            startingStats: PuppyStats(
                emotion: .happy,
                happiness: 80,
                energy: 90,
                health: 95,
                trust: 70
            ),
            endingStats: PuppyStats(
                emotion: puppyState.emotion,
                happiness: puppyState.happiness,
                energy: puppyState.energy,
                health: puppyState.health,
                trust: puppyState.trust
            ),
            screenTimeGoal: puppyState.brainRotAllowance,
            actualScreenTime: puppyState.usedAllowance,
            interactionCount: 5, // Mock value
            dominantEmotion: puppyState.emotion,
            overallPerformance: determinePerformance(),
            rewardsEarned: DayRewards(
                kibble: 25,
                chewToys: 1,
                achievements: Array(puppyState.achievementsUnlocked)
            ),
            streakCount: puppyState.streakCount,
            achievementsUnlocked: Array(puppyState.achievementsUnlocked)
        )
    }
    
    private func determinePerformance() -> DayPerformance {
        let usageRatio = puppyViewModel.puppyState.usedAllowance / puppyViewModel.puppyState.brainRotAllowance
        let averageStats = (puppyViewModel.puppyState.happiness + 
                           puppyViewModel.puppyState.health + 
                           puppyViewModel.puppyState.trust) / 3.0
        
        if usageRatio <= 0.8 && averageStats >= 80 {
            return .excellent
        } else if usageRatio <= 1.0 && averageStats >= 60 {
            return .good
        } else if usageRatio <= 1.2 && averageStats >= 40 {
            return .fair
        } else {
            return .poor
        }
    }
    
    private func handlePuppyStateChange(_ puppyState: PuppyState) {
        // Trigger appropriate feedback based on state changes
        switch puppyState.reactionState {
        case .kibbleDrop:
            feedbackManager.triggerEvent(.kibbleDrop, intensity: 2)
        case .celebration:
            feedbackManager.triggerEvent(.celebration, intensity: 3)
        case .disappointment:
            feedbackManager.triggerEvent(.disappointment, intensity: 1)
        case .toyShatter:
            feedbackManager.triggerEvent(.toyShatter, intensity: 3)
        default:
            break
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
    
    private func updateAllowanceIndicator() {
        let usagePercentage = puppyViewModel.puppyState.usedAllowance / puppyViewModel.puppyState.brainRotAllowance
        
        let indicator: AllowanceIndicator
        if usagePercentage <= 0.8 {
            indicator = .excellent
        } else if usagePercentage <= 1.0 {
            indicator = .approaching
        } else {
            indicator = .exceeded
        }
        
        // This would update the puppy animation view's allowance indicator
        // For now, we'll trigger appropriate feedback
        switch indicator {
        case .excellent:
            feedbackManager.triggerEvent(.celebration, intensity: 1)
        case .approaching:
            feedbackManager.triggerEvent(.disappointment, intensity: 1)
        case .exceeded:
            feedbackManager.triggerEvent(.toyShatter, intensity: 2)
        case .normal:
            break
        }
    }
}

// MARK: - Supporting Views

struct InteractionButton: View {
    let icon: String
    let label: String
    let color: Color
    let isEnabled: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(isEnabled ? .white : .gray)
                
                Text(label)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(isEnabled ? .white : .gray)
            }
            .frame(width: 60, height: 60)
            .background(isEnabled ? color : Color.gray.opacity(0.3))
            .cornerRadius(16)
            .scaleEffect(isEnabled ? 1.0 : 0.9)
            .animation(.easeInOut(duration: 0.2), value: isEnabled)
        }
        .disabled(!isEnabled)
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    let progress: Double
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
            
            Text(value)
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(.textPrimary)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.textSecondary)
            
            // Progress bar
            ProgressView(value: progress)
                .progressViewStyle(LinearProgressViewStyle(tint: color))
                .scaleEffect(x: 1, y: 0.5)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color.backgroundCard)
        .cornerRadius(16)
        .cardShadow()
    }
}

struct QuickActionCard: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(color)
                    .frame(width: 24, height: 24)
                
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.textPrimary)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.backgroundCard)
            .cornerRadius(12)
            .cardShadow()
        }
    }
}

struct MissionPreviewCard: View {
    let mission: Mission
    @EnvironmentObject var rewardsViewModel: RewardsViewModel
    
    var body: some View {
        HStack(spacing: 12) {
            // Mission icon
            Image(systemName: mission.type.iconName)
                .font(.title3)
                .foregroundColor(.primaryBlue)
                .frame(width: 24, height: 24)
            
            // Mission info
            VStack(alignment: .leading, spacing: 2) {
                Text(mission.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.textPrimary)
                    .lineLimit(1)
                
                Text("\(mission.currentProgress)/\(mission.targetValue)")
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }
            
            Spacer()
            
            // Kibble reward
            HStack(spacing: 4) {
                Image(systemName: "heart.fill")
                    .font(.caption2)
                    .foregroundColor(.primaryOrange)
                
                Text("\(mission.kibbleReward)")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.textPrimary)
            }
            
            // Progress indicator
            Circle()
                .stroke(Color.gray.opacity(0.3), lineWidth: 2)
                .overlay(
                    Circle()
                        .trim(from: 0, to: mission.progressPercentage)
                        .stroke(Color.primaryBlue, lineWidth: 2)
                        .rotationEffect(.degrees(-90))
                )
                .frame(width: 20, height: 20)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.backgroundCard)
        .cornerRadius(12)
        .cardShadow()
    }
}

// MARK: - Placeholder Views

struct PuppyAnimationView: View {
    let emotion: PuppyEmotion
    let isAnimating: Bool
    let animationName: String
    
    var body: some View {
        // Placeholder for actual Lottie animation
        ZStack {
            Circle()
                .fill(Color.white.opacity(0.3))
                .frame(width: 150, height: 150)
            
            Text("🐕")
                .font(.system(size: 80))
                .scaleEffect(isAnimating ? 1.2 : 1.0)
                .rotationEffect(.degrees(isAnimating ? 10 : 0))
                .animation(.easeInOut(duration: 0.5).repeatCount(3), value: isAnimating)
        }
    }
}

struct PuppyStatsSheet: View {
    @EnvironmentObject var puppyViewModel: PuppyViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Detailed stats would go here
                    Text("Detailed puppy statistics")
                        .font(.title2)
                    
                    // Placeholder for detailed stats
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
}

struct InteractionMenuSheet: View {
    @Binding var selectedInteraction: InteractionType?
    @EnvironmentObject var puppyViewModel: PuppyViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Interaction menu placeholder")
            }
            .navigationTitle("Interact")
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
}

enum InteractionType {
    case feed
    case play
    case pet
    case customize
}

#Preview {
    HomeView()
        .environmentObject(PuppyViewModel())
        .environmentObject(RewardsViewModel())
}