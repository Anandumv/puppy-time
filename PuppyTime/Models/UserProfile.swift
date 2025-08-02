import Foundation

/// User profile containing all user data and progress
struct UserProfile: Codable, Identifiable, Equatable {
    let id: UUID
    var username: String
    var email: String?
    var avatarURL: String?
    var createdAt: Date
    var lastActiveDate: Date
    
    // Progress tracking
    var kibbleBalance: KibbleBalance
    var currentStreak: Int
    var longestStreak: Int
    var daysActive: Int
    var totalScreenTimeReduction: TimeInterval
    
    // Puppy relationship
    var puppyState: PuppyState
    var puppyName: String
    var puppyCustomization: PuppyCustomization
    
    // Missions and rewards
    var activeMissions: [Mission]
    var completedMissions: [UUID]
    var purchasedItems: [UUID]
    var unlockedAchievements: [Achievement]
    
    // Analytics and history
    var screenTimeHistory: [Date: ScreenTimeData]
    var emotionHistory: [PuppyEmotion: Int] // Days spent in each emotion
    var weeklyGoals: WeeklyGoals
    var preferences: UserPreferences
    
    // Computed properties
    var totalMissionsCompleted: Int {
        return completedMissions.count
    }
    
    var averageDailyScreenTime: TimeInterval {
        guard !screenTimeHistory.isEmpty else { return 0 }
        let totalTime = screenTimeHistory.values.reduce(0) { $0 + $1.totalScreenTime }
        return totalTime / Double(screenTimeHistory.count)
    }
    
    var currentWeekProgress: Double {
        let thisWeek = getThisWeekScreenTime()
        guard weeklyGoals.screenTimeGoal > 0 else { return 0 }
        return min(1.0, thisWeek / (weeklyGoals.screenTimeGoal * 7))
    }
    
    var puppyHappinessAverage: Double {
        let recentHistory = Array(screenTimeHistory.values.suffix(7))
        guard !recentHistory.isEmpty else { return puppyState.happiness }
        
        // This is simplified - in real app would track puppy happiness over time
        return puppyState.happiness
    }
    
    init(
        id: UUID = UUID(),
        username: String,
        email: String? = nil,
        avatarURL: String? = nil,
        createdAt: Date = Date(),
        lastActiveDate: Date = Date(),
        kibbleBalance: KibbleBalance = KibbleBalance(),
        currentStreak: Int = 0,
        longestStreak: Int = 0,
        daysActive: Int = 1,
        totalScreenTimeReduction: TimeInterval = 0,
        puppyState: PuppyState = PuppyState(),
        puppyName: String = "Buddy",
        puppyCustomization: PuppyCustomization = PuppyCustomization(),
        activeMissions: [Mission] = [],
        completedMissions: [UUID] = [],
        purchasedItems: [UUID] = [],
        unlockedAchievements: [Achievement] = [],
        screenTimeHistory: [Date: ScreenTimeData] = [:],
        emotionHistory: [PuppyEmotion: Int] = [:],
        weeklyGoals: WeeklyGoals = WeeklyGoals(),
        preferences: UserPreferences = UserPreferences()
    ) {
        self.id = id
        self.username = username
        self.email = email
        self.avatarURL = avatarURL
        self.createdAt = createdAt
        self.lastActiveDate = lastActiveDate
        self.kibbleBalance = kibbleBalance
        self.currentStreak = currentStreak
        self.longestStreak = longestStreak
        self.daysActive = daysActive
        self.totalScreenTimeReduction = totalScreenTimeReduction
        self.puppyState = puppyState
        self.puppyName = puppyName
        self.puppyCustomization = puppyCustomization
        self.activeMissions = activeMissions
        self.completedMissions = completedMissions
        self.purchasedItems = purchasedItems
        self.unlockedAchievements = unlockedAchievements
        self.screenTimeHistory = screenTimeHistory
        self.emotionHistory = emotionHistory
        self.weeklyGoals = weeklyGoals
        self.preferences = preferences
    }
    
    /// Update user activity and maintain streak
    mutating func updateActivity() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let lastActive = calendar.startOfDay(for: lastActiveDate)
        
        // Update last active date
        lastActiveDate = Date()
        
        // Calculate days since last activity
        let daysSince = calendar.dateComponents([.day], from: lastActive, to: today).day ?? 0
        
        if daysSince == 0 {
            // Same day, no change to streak
            return
        } else if daysSince == 1 {
            // Consecutive day, increment streak
            currentStreak += 1
            daysActive += 1
            longestStreak = max(longestStreak, currentStreak)
        } else {
            // Missed days, reset streak
            currentStreak = 1
            daysActive += 1
        }
    }
    
    /// Add screen time data for a specific date
    mutating func addScreenTimeData(_ data: ScreenTimeData) {
        let calendar = Calendar.current
        let dateKey = calendar.startOfDay(for: data.date)
        screenTimeHistory[dateKey] = data
        
        // Update puppy state based on screen time
        puppyState.updateFromScreenTime(data)
        
        // Update emotion history
        emotionHistory[puppyState.emotion, default: 0] += 1
        
        // Check for kibble rewards
        checkAndAwardKibble(for: data)
    }
    
    /// Purchase an item if user has enough kibble
    mutating func purchaseItem(_ item: RewardItem) -> Bool {
        guard kibbleBalance.spendKibble(item.cost) else { return false }
        
        purchasedItems.append(item.id)
        
        // Apply item effects
        if item.category == .treats {
            puppyState.feed()
        } else if item.category == .toys {
            puppyState.play()
        }
        
        return true
    }
    
    /// Complete a mission and award kibble
    mutating func completeMission(_ mission: Mission) {
        guard !completedMissions.contains(mission.id) else { return }
        
        completedMissions.append(mission.id)
        kibbleBalance.addKibble(mission.kibbleReward, reason: .missionComplete)
        
        // Remove from active missions
        activeMissions.removeAll { $0.id == mission.id }
        
        // Check for achievements
        checkForAchievements()
    }
    
    /// Get this week's total screen time
    private func getThisWeekScreenTime() -> TimeInterval {
        let calendar = Calendar.current
        let now = Date()
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: now) ?? now
        
        return screenTimeHistory
            .filter { $0.key >= weekAgo }
            .reduce(0) { $0 + $1.value.totalScreenTime }
    }
    
    /// Check and award kibble based on screen time data
    private mutating func checkAndAwardKibble(for data: ScreenTimeData) {
        // Award kibble for meeting daily screen time goal
        if data.isWithinHealthyRange {
            kibbleBalance.addKibble(KibbleEarnReason.screenTimeGoal.baseAmount, reason: .screenTimeGoal)
        }
        
        // Award daily check-in kibble
        kibbleBalance.addKibble(KibbleEarnReason.dailyCheck.baseAmount, reason: .dailyCheck)
        
        // Award streak bonuses
        if currentStreak > 0 && currentStreak % 7 == 0 {
            let streakBonus = KibbleEarnReason.streak.baseAmount * (currentStreak / 7)
            kibbleBalance.addKibble(streakBonus, reason: .streak)
        }
    }
    
    /// Check for new achievements
    private mutating func checkForAchievements() {
        let newAchievements = Achievement.allCases.filter { achievement in
            !unlockedAchievements.contains(achievement) && achievement.isUnlocked(by: self)
        }
        
        unlockedAchievements.append(contentsOf: newAchievements)
        
        // Award kibble for achievements
        for achievement in newAchievements {
            kibbleBalance.addKibble(achievement.kibbleReward)
        }
    }
}

/// User preferences and settings
struct UserPreferences: Codable, Equatable {
    var notificationsEnabled: Bool
    var reminderFrequency: ReminderFrequency
    var screenTimeGoalHours: Double
    var quietHours: QuietHours?
    var appIconStyle: AppIconStyle
    var hapticFeedback: Bool
    var soundEffects: Bool
    var puppyAnimationSpeed: AnimationSpeed
    
    init(
        notificationsEnabled: Bool = true,
        reminderFrequency: ReminderFrequency = .moderate,
        screenTimeGoalHours: Double = 2.0,
        quietHours: QuietHours? = nil,
        appIconStyle: AppIconStyle = .default,
        hapticFeedback: Bool = true,
        soundEffects: Bool = true,
        puppyAnimationSpeed: AnimationSpeed = .normal
    ) {
        self.notificationsEnabled = notificationsEnabled
        self.reminderFrequency = reminderFrequency
        self.screenTimeGoalHours = screenTimeGoalHours
        self.quietHours = quietHours
        self.appIconStyle = appIconStyle
        self.hapticFeedback = hapticFeedback
        self.soundEffects = soundEffects
        self.puppyAnimationSpeed = puppyAnimationSpeed
    }
}

enum ReminderFrequency: String, CaseIterable, Codable {
    case minimal = "minimal"
    case moderate = "moderate"
    case frequent = "frequent"
    case off = "off"
    
    var displayName: String {
        switch self {
        case .minimal: return "Minimal"
        case .moderate: return "Moderate"
        case .frequent: return "Frequent"
        case .off: return "Off"
        }
    }
    
    var intervalMinutes: Int {
        switch self {
        case .minimal: return 180 // 3 hours
        case .moderate: return 120 // 2 hours
        case .frequent: return 60 // 1 hour
        case .off: return 0
        }
    }
}

struct QuietHours: Codable, Equatable {
    let startTime: Date
    let endTime: Date
    let enabled: Bool
    
    func isInQuietHours() -> Bool {
        guard enabled else { return false }
        
        let calendar = Calendar.current
        let now = Date()
        let currentTime = calendar.dateComponents([.hour, .minute], from: now)
        let startComponents = calendar.dateComponents([.hour, .minute], from: startTime)
        let endComponents = calendar.dateComponents([.hour, .minute], from: endTime)
        
        // Convert to minutes for easier comparison
        let currentMinutes = (currentTime.hour ?? 0) * 60 + (currentTime.minute ?? 0)
        let startMinutes = (startComponents.hour ?? 0) * 60 + (startComponents.minute ?? 0)
        let endMinutes = (endComponents.hour ?? 0) * 60 + (endComponents.minute ?? 0)
        
        if startMinutes <= endMinutes {
            // Same day range
            return currentMinutes >= startMinutes && currentMinutes <= endMinutes
        } else {
            // Overnight range
            return currentMinutes >= startMinutes || currentMinutes <= endMinutes
        }
    }
}

enum AppIconStyle: String, CaseIterable, Codable {
    case `default` = "default"
    case minimalist = "minimalist"
    case colorful = "colorful"
    case dark = "dark"
    
    var displayName: String {
        switch self {
        case .default: return "Default"
        case .minimalist: return "Minimalist"
        case .colorful: return "Colorful"
        case .dark: return "Dark"
        }
    }
}

enum AnimationSpeed: String, CaseIterable, Codable {
    case slow = "slow"
    case normal = "normal"
    case fast = "fast"
    
    var displayName: String {
        switch self {
        case .slow: return "Slow"
        case .normal: return "Normal"
        case .fast: return "Fast"
        }
    }
    
    var multiplier: Double {
        switch self {
        case .slow: return 1.5
        case .normal: return 1.0
        case .fast: return 0.7
        }
    }
}

/// Weekly goals for screen time management
struct WeeklyGoals: Codable, Equatable {
    var screenTimeGoal: TimeInterval // Daily goal in seconds
    var pickupGoal: Int // Daily pickup goal
    var streakGoal: Int // Consecutive days goal
    var kibbleGoal: Int // Weekly kibble earning goal
    
    init(
        screenTimeGoal: TimeInterval = 2 * 3600, // 2 hours
        pickupGoal: Int = 50,
        streakGoal: Int = 7,
        kibbleGoal: Int = 350
    ) {
        self.screenTimeGoal = screenTimeGoal
        self.pickupGoal = pickupGoal
        self.streakGoal = streakGoal
        self.kibbleGoal = kibbleGoal
    }
    
    var formattedScreenTimeGoal: String {
        let hours = Int(screenTimeGoal) / 3600
        let minutes = Int(screenTimeGoal % 3600) / 60
        return "\(hours)h \(minutes)m"
    }
}

/// Puppy customization options
struct PuppyCustomization: Codable, Equatable {
    var breed: PuppyBreed
    var primaryColor: String
    var secondaryColor: String
    var accessories: [String] // Item IDs
    var background: String
    var size: PuppySize
    
    init(
        breed: PuppyBreed = .golden,
        primaryColor: String = "#D2691E",
        secondaryColor: String = "#FFFFFF",
        accessories: [String] = [],
        background: String = "default",
        size: PuppySize = .medium
    ) {
        self.breed = breed
        self.primaryColor = primaryColor
        self.secondaryColor = secondaryColor
        self.accessories = accessories
        self.background = background
        self.size = size
    }
}

enum PuppyBreed: String, CaseIterable, Codable {
    case golden = "golden"
    case labrador = "labrador"
    case husky = "husky"
    case poodle = "poodle"
    case bulldog = "bulldog"
    case corgi = "corgi"
    
    var displayName: String {
        switch self {
        case .golden: return "Golden Retriever"
        case .labrador: return "Labrador"
        case .husky: return "Husky"
        case .poodle: return "Poodle"
        case .bulldog: return "Bulldog"
        case .corgi: return "Corgi"
        }
    }
    
    var baseAnimationName: String {
        return "puppy_\(rawValue)"
    }
}

enum PuppySize: String, CaseIterable, Codable {
    case small = "small"
    case medium = "medium"
    case large = "large"
    
    var displayName: String {
        switch self {
        case .small: return "Small"
        case .medium: return "Medium"
        case .large: return "Large"
        }
    }
    
    var scaleMultiplier: Double {
        switch self {
        case .small: return 0.8
        case .medium: return 1.0
        case .large: return 1.2
        }
    }
}

/// Achievement system
enum Achievement: String, CaseIterable, Codable {
    case firstDay = "first_day"
    case weekStreak = "week_streak"
    case monthStreak = "month_streak"
    case hundredKibble = "hundred_kibble"
    case thousandKibble = "thousand_kibble"
    case firstMission = "first_mission"
    case tenMissions = "ten_missions"
    case happyPuppy = "happy_puppy"
    case screenTimeGoal = "screen_time_goal"
    
    var displayName: String {
        switch self {
        case .firstDay: return "First Day"
        case .weekStreak: return "Week Warrior"
        case .monthStreak: return "Month Master"
        case .hundredKibble: return "Kibble Collector"
        case .thousandKibble: return "Kibble King"
        case .firstMission: return "Mission Started"
        case .tenMissions: return "Mission Master"
        case .happyPuppy: return "Happy Puppy"
        case .screenTimeGoal: return "Goal Getter"
        }
    }
    
    var description: String {
        switch self {
        case .firstDay: return "Welcome to PuppyTime!"
        case .weekStreak: return "Maintain a 7-day streak"
        case .monthStreak: return "Maintain a 30-day streak"
        case .hundredKibble: return "Earn 100 total Kibble"
        case .thousandKibble: return "Earn 1000 total Kibble"
        case .firstMission: return "Complete your first mission"
        case .tenMissions: return "Complete 10 missions"
        case .happyPuppy: return "Keep puppy happy for 7 days"
        case .screenTimeGoal: return "Meet your screen time goal"
        }
    }
    
    var iconName: String {
        switch self {
        case .firstDay: return "star.fill"
        case .weekStreak: return "flame.fill"
        case .monthStreak: return "crown.fill"
        case .hundredKibble: return "dollarsign.circle.fill"
        case .thousandKibble: return "banknote.fill"
        case .firstMission: return "checkmark.circle.fill"
        case .tenMissions: return "target"
        case .happyPuppy: return "heart.fill"
        case .screenTimeGoal: return "timer"
        }
    }
    
    var kibbleReward: Int {
        switch self {
        case .firstDay: return 50
        case .weekStreak: return 100
        case .monthStreak: return 500
        case .hundredKibble: return 25
        case .thousandKibble: return 200
        case .firstMission: return 30
        case .tenMissions: return 150
        case .happyPuppy: return 75
        case .screenTimeGoal: return 40
        }
    }
    
    func isUnlocked(by profile: UserProfile) -> Bool {
        switch self {
        case .firstDay:
            return profile.daysActive >= 1
        case .weekStreak:
            return profile.currentStreak >= 7
        case .monthStreak:
            return profile.currentStreak >= 30
        case .hundredKibble:
            return profile.kibbleBalance.totalEarned >= 100
        case .thousandKibble:
            return profile.kibbleBalance.totalEarned >= 1000
        case .firstMission:
            return profile.totalMissionsCompleted >= 1
        case .tenMissions:
            return profile.totalMissionsCompleted >= 10
        case .happyPuppy:
            return profile.emotionHistory[.happy, default: 0] >= 7
        case .screenTimeGoal:
            return profile.screenTimeHistory.values.contains { $0.isWithinHealthyRange }
        }
    }
}