import Foundation
import Combine

/// ViewModel for managing user profile and analytics
@MainActor
class ProfileViewModel: ObservableObject {
    @Published var userProfile: UserProfile?
    @Published var screenTimeInsights: ScreenTimeInsights?
    @Published var weeklyData: WeeklyScreenTimeData?
    @Published var achievements: [Achievement] = []
    @Published var recentActivity: [ActivityItem] = []
    @Published var isLoading = false
    @Published var error: String?
    @Published var showingSettings = false
    @Published var showingBackup = false
    
    // Settings
    @Published var preferences: UserPreferences = UserPreferences()
    @Published var showingGoalPicker = false
    @Published var showingQuietHours = false
    
    private var cancellables = Set<AnyCancellable>()
    private let firebaseService = FirebaseService.shared
    private let screenTimeService = ScreenTimeService.shared
    private let notificationService = NotificationService.shared
    
    init() {
        loadProfileData()
        setupSubscriptions()
    }
    
    // MARK: - Public Methods
    
    /// Load user profile data
    func loadProfileData() {
        Task {
            await refreshData()
        }
    }
    
    /// Refresh all profile data
    func refreshData() async {
        isLoading = true
        error = nil
        
        do {
            // Load user profile
            userProfile = try await firebaseService.loadUserProfile()
            
            // Load screen time insights
            screenTimeInsights = screenTimeService.getScreenTimeInsights()
            
            // Load weekly data
            weeklyData = screenTimeService.weeklyData
            
            // Update achievements
            if let profile = userProfile {
                achievements = profile.unlockedAchievements
                preferences = profile.preferences
                generateRecentActivity()
            }
            
        } catch {
            self.error = "Failed to load profile data: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    /// Update user preferences
    func updatePreferences(_ newPreferences: UserPreferences) async {
        guard var profile = userProfile else { return }
        
        isLoading = true
        
        do {
            profile.preferences = newPreferences
            try await firebaseService.saveUserProfile(profile)
            
            userProfile = profile
            preferences = newPreferences
            
            // Update notification settings
            if newPreferences.notificationsEnabled {
                notificationService.scheduleScreenTimeReminder(frequency: newPreferences.reminderFrequency)
                notificationService.scheduleDailyCheckIn()
            } else {
                notificationService.cancelAllNotifications()
            }
            
        } catch {
            self.error = "Failed to update preferences: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    /// Update weekly goals
    func updateWeeklyGoals(_ goals: WeeklyGoals) async {
        guard var profile = userProfile else { return }
        
        isLoading = true
        
        do {
            profile.weeklyGoals = goals
            try await firebaseService.saveUserProfile(profile)
            userProfile = profile
        } catch {
            self.error = "Failed to update goals: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    /// Create backup of user data
    func createBackup() async -> String? {
        isLoading = true
        
        do {
            let backup = try await firebaseService.createBackup()
            isLoading = false
            return "Backup created successfully on \(DateFormatter.medium.string(from: backup.createdAt))"
        } catch {
            self.error = "Failed to create backup: \(error.localizedDescription)"
            isLoading = false
            return nil
        }
    }
    
    /// Export user data
    func exportData() -> Data? {
        guard let profile = userProfile else { return nil }
        
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = .prettyPrinted
            return try encoder.encode(profile)
        } catch {
            self.error = "Failed to export data: \(error.localizedDescription)"
            return nil
        }
    }
    
    /// Reset all data
    func resetAllData() async {
        isLoading = true
        
        do {
            // Sign out and clear local data
            try firebaseService.signOut()
            await LocalDataManager.shared.clearAllData()
            
            // Clear published properties
            userProfile = nil
            screenTimeInsights = nil
            weeklyData = nil
            achievements = []
            recentActivity = []
            preferences = UserPreferences()
            
        } catch {
            self.error = "Failed to reset data: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    /// Get formatted screen time statistics
    func getScreenTimeStats() -> ScreenTimeStats? {
        guard let profile = userProfile else { return nil }
        
        let totalScreenTime = profile.screenTimeHistory.values.reduce(0) { $0 + $1.totalScreenTime }
        let averageDaily = profile.averageDailyScreenTime
        let daysTracked = profile.screenTimeHistory.count
        
        return ScreenTimeStats(
            totalTime: totalScreenTime,
            averageDaily: averageDaily,
            daysTracked: daysTracked,
            weeklyGoalProgress: profile.currentWeekProgress,
            streakDays: profile.currentStreak,
            totalReduction: profile.totalScreenTimeReduction
        )
    }
    
    /// Get puppy care statistics
    func getPuppyCareStats() -> PuppyCareStats? {
        guard let profile = userProfile else { return nil }
        
        let timesPlayed = profile.puppyState.lastPlayed != nil ? 1 : 0 // Simplified
        let timesFed = profile.puppyState.lastFed != nil ? 1 : 0 // Simplified
        let averageHappiness = profile.puppyHappinessAverage
        let daysWithHappyPuppy = profile.emotionHistory[.happy] ?? 0
        
        return PuppyCareStats(
            timesPlayed: timesPlayed,
            timesFed: timesFed,
            averageHappiness: averageHappiness,
            daysWithHappyPuppy: daysWithHappyPuppy,
            currentEmotion: profile.puppyState.emotion
        )
    }
    
    /// Get achievement progress
    func getAchievementProgress() -> [AchievementProgress] {
        guard let profile = userProfile else { return [] }
        
        return Achievement.allCases.map { achievement in
            AchievementProgress(
                achievement: achievement,
                isUnlocked: achievements.contains(achievement),
                progress: calculateAchievementProgress(achievement, profile: profile)
            )
        }
    }
    
    // MARK: - Private Methods
    
    private func setupSubscriptions() {
        // Monitor screen time data changes
        screenTimeService.$currentScreenTimeData
            .compactMap { $0 }
            .sink { [weak self] _ in
                Task { @MainActor in
                    self?.screenTimeInsights = self?.screenTimeService.getScreenTimeInsights()
                }
            }
            .store(in: &cancellables)
        
        // Monitor weekly data changes
        screenTimeService.$weeklyData
            .sink { [weak self] weeklyData in
                self?.weeklyData = weeklyData
            }
            .store(in: &cancellables)
    }
    
    private func generateRecentActivity() {
        guard let profile = userProfile else { return }
        
        var activities: [ActivityItem] = []
        
        // Add recent achievements
        for achievement in achievements.suffix(3) {
            activities.append(ActivityItem(
                id: UUID(),
                type: .achievementUnlocked,
                title: "Achievement Unlocked",
                description: achievement.displayName,
                timestamp: Date(), // Would need to track actual unlock time
                iconName: achievement.iconName
            ))
        }
        
        // Add recent mission completions
        let recentCompletions = profile.completedMissions.suffix(3)
        for _ in recentCompletions {
            activities.append(ActivityItem(
                id: UUID(),
                type: .missionCompleted,
                title: "Mission Completed",
                description: "Earned Kibble rewards",
                timestamp: Date(), // Would need actual completion time
                iconName: "checkmark.circle.fill"
            ))
        }
        
        // Add screen time milestones
        if profile.currentStreak > 0 {
            activities.append(ActivityItem(
                id: UUID(),
                type: .streakMilestone,
                title: "Streak Active",
                description: "\(profile.currentStreak) days of healthy habits",
                timestamp: Date(),
                iconName: "flame.fill"
            ))
        }
        
        // Sort by timestamp and take most recent
        recentActivity = activities.sorted { $0.timestamp > $1.timestamp }.prefix(5).map { $0 }
    }
    
    private func calculateAchievementProgress(_ achievement: Achievement, profile: UserProfile) -> Double {
        switch achievement {
        case .firstDay:
            return profile.daysActive >= 1 ? 1.0 : Double(profile.daysActive)
            
        case .weekStreak:
            return min(1.0, Double(profile.currentStreak) / 7.0)
            
        case .monthStreak:
            return min(1.0, Double(profile.currentStreak) / 30.0)
            
        case .hundredKibble:
            return min(1.0, Double(profile.kibbleBalance.totalEarned) / 100.0)
            
        case .thousandKibble:
            return min(1.0, Double(profile.kibbleBalance.totalEarned) / 1000.0)
            
        case .firstMission:
            return profile.totalMissionsCompleted >= 1 ? 1.0 : 0.0
            
        case .tenMissions:
            return min(1.0, Double(profile.totalMissionsCompleted) / 10.0)
            
        case .happyPuppy:
            let happyDays = profile.emotionHistory[.happy] ?? 0
            return min(1.0, Double(happyDays) / 7.0)
            
        case .screenTimeGoal:
            let healthyDays = profile.screenTimeHistory.values.filter { $0.isWithinHealthyRange }.count
            return healthyDays > 0 ? 1.0 : 0.0
        }
    }
}

// MARK: - Supporting Types

struct ScreenTimeStats {
    let totalTime: TimeInterval
    let averageDaily: TimeInterval
    let daysTracked: Int
    let weeklyGoalProgress: Double
    let streakDays: Int
    let totalReduction: TimeInterval
    
    var formattedTotalTime: String {
        let hours = Int(totalTime) / 3600
        return "\(hours)h"
    }
    
    var formattedAverageDaily: String {
        let hours = Int(averageDaily) / 3600
        let minutes = Int(averageDaily % 3600) / 60
        return "\(hours)h \(minutes)m"
    }
    
    var formattedReduction: String {
        let hours = Int(totalReduction) / 3600
        return "\(hours)h saved"
    }
}

struct PuppyCareStats {
    let timesPlayed: Int
    let timesFed: Int
    let averageHappiness: Double
    let daysWithHappyPuppy: Int
    let currentEmotion: PuppyEmotion
    
    var formattedHappiness: String {
        return "\(Int(averageHappiness))%"
    }
}

struct AchievementProgress {
    let achievement: Achievement
    let isUnlocked: Bool
    let progress: Double
    
    var progressText: String {
        if isUnlocked {
            return "Unlocked"
        } else {
            return "\(Int(progress * 100))%"
        }
    }
}

struct ActivityItem: Identifiable {
    let id: UUID
    let type: ActivityType
    let title: String
    let description: String
    let timestamp: Date
    let iconName: String
}

enum ActivityType {
    case achievementUnlocked
    case missionCompleted
    case streakMilestone
    case itemPurchased
    case goalReached
}

// MARK: - Extensions

extension DateFormatter {
    static let medium: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()
}