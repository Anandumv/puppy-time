import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var profileViewModel: ProfileViewModel
    @State private var showingSettings = false
    @State private var showingAchievements = false
    @State private var showingDataExport = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Profile header
                    profileHeader
                    
                    // Quick stats
                    quickStatsSection
                    
                    // Screen time analytics
                    screenTimeSection
                    
                    // Puppy care stats
                    puppyCareSection
                    
                    // Achievements preview
                    achievementsSection
                    
                    // Recent activity
                    recentActivitySection
                    
                    Spacer(minLength: 100)
                }
                .padding(.horizontal, 20)
            }
            .background(Color.backgroundLight.ignoresSafeArea())
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingSettings = true
                    }) {
                        Image(systemName: "gearshape.fill")
                            .foregroundColor(.primaryBlue)
                    }
                }
            }
            .refreshable {
                await profileViewModel.refreshData()
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
                    .environmentObject(profileViewModel)
            }
            .sheet(isPresented: $showingAchievements) {
                AchievementsView()
                    .environmentObject(profileViewModel)
            }
            .sheet(isPresented: $showingDataExport) {
                DataExportView()
                    .environmentObject(profileViewModel)
            }
        }
    }
    
    // MARK: - Profile Header
    
    private var profileHeader: some View {
        VStack(spacing: 16) {
            // Avatar and basic info
            HStack(spacing: 16) {
                // Avatar placeholder
                Circle()
                    .fill(Color.primaryBlue.opacity(0.2))
                    .frame(width: 80, height: 80)
                    .overlay(
                        Text(profileViewModel.userProfile?.username.prefix(2).uppercased() ?? "PU")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.primaryBlue)
                    )
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(profileViewModel.userProfile?.username ?? "Puppy User")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.textPrimary)
                    
                    Text("Member since \(profileViewModel.userProfile?.createdAt ?? Date(), style: .date)")
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                    
                    // Streak indicator
                    HStack(spacing: 6) {
                        Image(systemName: "flame.fill")
                            .foregroundColor(.primaryOrange)
                            .font(.caption)
                        
                        Text("\(profileViewModel.userProfile?.currentStreak ?? 0) day streak")
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(.textPrimary)
                    }
                }
                
                Spacer()
            }
            
            // Quick actions
            HStack(spacing: 12) {
                QuickActionButton(
                    icon: "trophy.fill",
                    label: "Achievements",
                    color: .primaryOrange
                ) {
                    showingAchievements = true
                }
                
                QuickActionButton(
                    icon: "gearshape.fill",
                    label: "Settings",
                    color: .primaryBlue
                ) {
                    showingSettings = true
                }
                
                QuickActionButton(
                    icon: "square.and.arrow.up",
                    label: "Export",
                    color: .primaryGreen
                ) {
                    showingDataExport = true
                }
            }
        }
        .padding(20)
        .background(Color.backgroundCard)
        .cornerRadius(20)
        .cardShadow()
    }
    
    // MARK: - Quick Stats Section
    
    private var quickStatsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Overview")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.textPrimary)
            
            HStack(spacing: 12) {
                StatCardSmall(
                    title: "Days Active",
                    value: "\(profileViewModel.userProfile?.daysActive ?? 0)",
                    icon: "calendar.circle.fill",
                    color: .primaryBlue
                )
                
                StatCardSmall(
                    title: "Total Kibble",
                    value: "\(profileViewModel.userProfile?.kibbleBalance.totalEarned ?? 0)",
                    icon: "heart.fill",
                    color: .primaryOrange
                )
                
                StatCardSmall(
                    title: "Missions Done",
                    value: "\(profileViewModel.userProfile?.totalMissionsCompleted ?? 0)",
                    icon: "checkmark.circle.fill",
                    color: .success
                )
            }
        }
    }
    
    // MARK: - Screen Time Section
    
    private var screenTimeSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Screen Time Analytics")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.textPrimary)
                
                Spacer()
                
                NavigationLink("View Details") {
                    ScreenTimeDetailView()
                        .environmentObject(profileViewModel)
                }
                .font(.caption)
                .foregroundColor(.textAccent)
            }
            
            if let stats = profileViewModel.getScreenTimeStats() {
                ScreenTimeStatsCard(stats: stats)
            } else {
                EmptyStatsCard(
                    icon: "iphone",
                    title: "No Screen Time Data",
                    description: "Enable Screen Time tracking to see your analytics"
                )
            }
        }
    }
    
    // MARK: - Puppy Care Section
    
    private var puppyCareSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Puppy Care Stats")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.textPrimary)
            
            if let stats = profileViewModel.getPuppyCareStats() {
                PuppyCareStatsCard(stats: stats)
            } else {
                EmptyStatsCard(
                    icon: "pawprint.fill",
                    title: "No Puppy Data",
                    description: "Start interacting with your puppy to see stats"
                )
            }
        }
    }
    
    // MARK: - Achievements Section
    
    private var achievementsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Achievements")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.textPrimary)
                
                Spacer()
                
                Button("View All") {
                    showingAchievements = true
                }
                .font(.caption)
                .foregroundColor(.textAccent)
            }
            
            let achievementProgress = profileViewModel.getAchievementProgress()
            let recentAchievements = Array(achievementProgress.prefix(3))
            
            if !recentAchievements.isEmpty {
                LazyVStack(spacing: 8) {
                    ForEach(recentAchievements, id: \.achievement.rawValue) { progress in
                        AchievementProgressCard(progress: progress)
                    }
                }
            } else {
                EmptyStatsCard(
                    icon: "trophy",
                    title: "No Achievements Yet",
                    description: "Complete missions and maintain streaks to unlock achievements"
                )
            }
        }
    }
    
    // MARK: - Recent Activity Section
    
    private var recentActivitySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Recent Activity")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.textPrimary)
            
            if !profileViewModel.recentActivity.isEmpty {
                LazyVStack(spacing: 8) {
                    ForEach(profileViewModel.recentActivity) { activity in
                        ActivityCard(activity: activity)
                    }
                }
            } else {
                EmptyStatsCard(
                    icon: "clock",
                    title: "No Recent Activity",
                    description: "Your recent actions will appear here"
                )
            }
        }
    }
}

// MARK: - Supporting Views

struct QuickActionButton: View {
    let icon: String
    let label: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(color)
                
                Text(label)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.textPrimary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(color.opacity(0.1))
            .cornerRadius(12)
        }
    }
}

struct StatCardSmall: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(.textPrimary)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color.backgroundCard)
        .cornerRadius(12)
        .cardShadow()
    }
}

struct ScreenTimeStatsCard: View {
    let stats: ScreenTimeStats
    
    var body: some View {
        VStack(spacing: 16) {
            // Header stats
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Daily Average")
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                    
                    Text(stats.formattedAverageDaily)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.textPrimary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Streak Days")
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                    
                    Text("\(stats.streakDays)")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primaryOrange)
                }
            }
            
            // Weekly progress
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Weekly Goal Progress")
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                    
                    Spacer()
                    
                    Text("\(Int(stats.weeklyGoalProgress * 100))%")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.textPrimary)
                }
                
                ProgressView(value: stats.weeklyGoalProgress)
                    .progressViewStyle(LinearProgressViewStyle(tint: .primaryBlue))
                    .scaleEffect(x: 1, y: 1.5)
            }
            
            // Additional stats
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Total Tracked")
                        .font(.caption2)
                        .foregroundColor(.textSecondary)
                    
                    Text(stats.formattedTotalTime)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.textPrimary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Time Saved")
                        .font(.caption2)
                        .foregroundColor(.textSecondary)
                    
                    Text(stats.formattedReduction)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.success)
                }
            }
        }
        .padding(16)
        .background(Color.backgroundCard)
        .cornerRadius(16)
        .cardShadow()
    }
}

struct PuppyCareStatsCard: View {
    let stats: PuppyCareStats
    
    var body: some View {
        VStack(spacing: 16) {
            // Current emotion
            HStack {
                Image(systemName: "face.smiling.fill")
                    .font(.title2)
                    .foregroundColor(Color.emotionColor(for: stats.currentEmotion))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Current Mood")
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                    
                    Text(stats.currentEmotion.displayName)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.textPrimary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Happiness")
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                    
                    Text(stats.formattedHappiness)
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.success)
                }
            }
            
            // Care stats
            HStack(spacing: 20) {
                VStack(spacing: 4) {
                    Text("\(stats.timesPlayed)")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.primaryBlue)
                    
                    Text("Times Played")
                        .font(.caption2)
                        .foregroundColor(.textSecondary)
                        .multilineTextAlignment(.center)
                }
                
                VStack(spacing: 4) {
                    Text("\(stats.timesFed)")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.primaryGreen)
                    
                    Text("Times Fed")
                        .font(.caption2)
                        .foregroundColor(.textSecondary)
                        .multilineTextAlignment(.center)
                }
                
                VStack(spacing: 4) {
                    Text("\(stats.daysWithHappyPuppy)")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.primaryOrange)
                    
                    Text("Happy Days")
                        .font(.caption2)
                        .foregroundColor(.textSecondary)
                        .multilineTextAlignment(.center)
                }
            }
        }
        .padding(16)
        .background(Color.backgroundCard)
        .cornerRadius(16)
        .cardShadow()
    }
}

struct AchievementProgressCard: View {
    let progress: AchievementProgress
    
    var body: some View {
        HStack(spacing: 12) {
            // Achievement icon
            Image(systemName: progress.achievement.iconName)
                .font(.title3)
                .foregroundColor(progress.isUnlocked ? .primaryOrange : .textSecondary)
                .frame(width: 24, height: 24)
            
            // Achievement info
            VStack(alignment: .leading, spacing: 2) {
                Text(progress.achievement.displayName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.textPrimary)
                
                Text(progress.achievement.description)
                    .font(.caption)
                    .foregroundColor(.textSecondary)
                    .lineLimit(1)
            }
            
            Spacer()
            
            // Progress indicator
            if progress.isUnlocked {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title3)
                    .foregroundColor(.success)
            } else {
                Text(progress.progressText)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.textSecondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.backgroundCard)
        .cornerRadius(12)
        .cardShadow()
    }
}

struct ActivityCard: View {
    let activity: ActivityItem
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: activity.iconName)
                .font(.title3)
                .foregroundColor(.primaryBlue)
                .frame(width: 24, height: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(activity.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.textPrimary)
                
                Text(activity.description)
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }
            
            Spacer()
            
            Text(activity.timestamp, style: .relative)
                .font(.caption2)
                .foregroundColor(.textSecondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.backgroundCard)
        .cornerRadius(12)
        .cardShadow()
    }
}

struct EmptyStatsCard: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 40))
                .foregroundColor(.textSecondary)
            
            VStack(spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.textPrimary)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
        .background(Color.backgroundCard)
        .cornerRadius(16)
        .cardShadow()
    }
}

// MARK: - Placeholder Views

struct SettingsView: View {
    @EnvironmentObject var profileViewModel: ProfileViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                Section("Preferences") {
                    Text("Settings content placeholder")
                }
            }
            .navigationTitle("Settings")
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

struct AchievementsView: View {
    @EnvironmentObject var profileViewModel: ProfileViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                ForEach(profileViewModel.getAchievementProgress(), id: \.achievement.rawValue) { progress in
                    AchievementProgressCard(progress: progress)
                        .listRowInsets(EdgeInsets())
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                }
            }
            .listStyle(PlainListStyle())
            .navigationTitle("Achievements")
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

struct DataExportView: View {
    @EnvironmentObject var profileViewModel: ProfileViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Data export functionality placeholder")
                    .font(.title2)
            }
            .navigationTitle("Export Data")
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

struct ScreenTimeDetailView: View {
    @EnvironmentObject var profileViewModel: ProfileViewModel
    
    var body: some View {
        ScrollView {
            VStack {
                Text("Detailed screen time analytics placeholder")
                    .font(.title2)
            }
            .padding()
        }
        .navigationTitle("Screen Time Details")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    ProfileView()
        .environmentObject(ProfileViewModel())
}