import Foundation

/// Kibble currency earned through good screen time habits
struct KibbleBalance: Codable, Equatable {
    var totalEarned: Int
    var currentBalance: Int
    var totalSpent: Int
    var lastEarned: Date?
    var dailyEarnings: [Date: Int] // Track daily earnings
    
    init(
        totalEarned: Int = 0,
        currentBalance: Int = 0,
        totalSpent: Int = 0,
        lastEarned: Date? = nil,
        dailyEarnings: [Date: Int] = [:]
    ) {
        self.totalEarned = totalEarned
        self.currentBalance = currentBalance
        self.totalSpent = totalSpent
        self.lastEarned = lastEarned
        self.dailyEarnings = dailyEarnings
    }
    
    /// Add kibble to balance
    mutating func addKibble(_ amount: Int, reason: KibbleEarnReason = .general) {
        totalEarned += amount
        currentBalance += amount
        lastEarned = Date()
        
        // Track daily earnings
        let today = Calendar.current.startOfDay(for: Date())
        dailyEarnings[today, default: 0] += amount
    }
    
    /// Spend kibble if sufficient balance
    mutating func spendKibble(_ amount: Int) -> Bool {
        guard currentBalance >= amount else { return false }
        
        currentBalance -= amount
        totalSpent += amount
        return true
    }
    
    /// Calculate earnings for the current week
    var weeklyEarnings: Int {
        let calendar = Calendar.current
        let now = Date()
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: now) ?? now
        
        return dailyEarnings
            .filter { $0.key >= weekAgo }
            .reduce(0) { $0 + $1.value }
    }
}

enum KibbleEarnReason: String, CaseIterable, Codable {
    case screenTimeGoal = "screen_time_goal"
    case dailyCheck = "daily_check"
    case missionComplete = "mission_complete"
    case streak = "streak"
    case general = "general"
    
    var displayName: String {
        switch self {
        case .screenTimeGoal: return "Screen Time Goal"
        case .dailyCheck: return "Daily Check-in"
        case .missionComplete: return "Mission Complete"
        case .streak: return "Streak Bonus"
        case .general: return "General"
        }
    }
    
    var baseAmount: Int {
        switch self {
        case .screenTimeGoal: return 50
        case .dailyCheck: return 10
        case .missionComplete: return 25
        case .streak: return 100
        case .general: return 5
        }
    }
}

/// Items that can be purchased with Kibble
struct RewardItem: Codable, Identifiable, Equatable {
    let id: UUID
    let name: String
    let description: String
    let cost: Int
    let category: RewardCategory
    let rarity: ItemRarity
    let imageName: String
    let unlockRequirement: UnlockRequirement?
    var isPurchased: Bool
    var purchaseDate: Date?
    
    init(
        id: UUID = UUID(),
        name: String,
        description: String,
        cost: Int,
        category: RewardCategory,
        rarity: ItemRarity = .common,
        imageName: String,
        unlockRequirement: UnlockRequirement? = nil,
        isPurchased: Bool = false,
        purchaseDate: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.cost = cost
        self.category = category
        self.rarity = rarity
        self.imageName = imageName
        self.unlockRequirement = unlockRequirement
        self.isPurchased = isPurchased
        self.purchaseDate = purchaseDate
    }
    
    /// Check if item can be unlocked by user
    func canUnlock(with profile: UserProfile) -> Bool {
        guard let requirement = unlockRequirement else { return true }
        return requirement.isMet(by: profile)
    }
    
    mutating func purchase() {
        isPurchased = true
        purchaseDate = Date()
    }
}

enum RewardCategory: String, CaseIterable, Codable {
    case accessories = "accessories"
    case toys = "toys"
    case treats = "treats"
    case backgrounds = "backgrounds"
    case customization = "customization"
    case upgrades = "upgrades"
    
    var displayName: String {
        switch self {
        case .accessories: return "Accessories"
        case .toys: return "Toys"
        case .treats: return "Treats"
        case .backgrounds: return "Backgrounds"
        case .customization: return "Customization"
        case .upgrades: return "Upgrades"
        }
    }
    
    var iconName: String {
        switch self {
        case .accessories: return "crown.fill"
        case .toys: return "tennisball.fill"
        case .treats: return "heart.fill"
        case .backgrounds: return "photo.fill"
        case .customization: return "paintpalette.fill"
        case .upgrades: return "star.fill"
        }
    }
}

enum ItemRarity: String, CaseIterable, Codable {
    case common = "common"
    case uncommon = "uncommon"
    case rare = "rare"
    case epic = "epic"
    case legendary = "legendary"
    
    var displayName: String {
        switch self {
        case .common: return "Common"
        case .uncommon: return "Uncommon"
        case .rare: return "Rare"
        case .epic: return "Epic"
        case .legendary: return "Legendary"
        }
    }
    
    var color: String {
        switch self {
        case .common: return "#9E9E9E"
        case .uncommon: return "#4CAF50"
        case .rare: return "#2196F3"
        case .epic: return "#9C27B0"
        case .legendary: return "#FF9800"
        }
    }
    
    var multiplier: Double {
        switch self {
        case .common: return 1.0
        case .uncommon: return 1.2
        case .rare: return 1.5
        case .epic: return 2.0
        case .legendary: return 3.0
        }
    }
}

/// Requirements for unlocking certain items
enum UnlockRequirement: Codable, Equatable {
    case streakDays(Int)
    case totalKibbleEarned(Int)
    case missionsCompleted(Int)
    case daysActive(Int)
    case puppyEmotion(PuppyEmotion, daysRequired: Int)
    
    var description: String {
        switch self {
        case .streakDays(let days):
            return "Maintain a \(days)-day streak"
        case .totalKibbleEarned(let amount):
            return "Earn \(amount) total Kibble"
        case .missionsCompleted(let count):
            return "Complete \(count) missions"
        case .daysActive(let days):
            return "Use app for \(days) days"
        case .puppyEmotion(let emotion, let days):
            return "Keep puppy \(emotion.displayName.lowercased()) for \(days) days"
        }
    }
    
    func isMet(by profile: UserProfile) -> Bool {
        switch self {
        case .streakDays(let required):
            return profile.currentStreak >= required
        case .totalKibbleEarned(let required):
            return profile.kibbleBalance.totalEarned >= required
        case .missionsCompleted(let required):
            return profile.completedMissions.count >= required
        case .daysActive(let required):
            return profile.daysActive >= required
        case .puppyEmotion(let emotion, let daysRequired):
            // This would need to be tracked in profile
            return profile.emotionHistory[emotion, default: 0] >= daysRequired
        }
    }
}

/// Mission system for earning rewards
struct Mission: Codable, Identifiable, Equatable {
    let id: UUID
    let title: String
    let description: String
    let type: MissionType
    let targetValue: Int
    let currentProgress: Int
    let kibbleReward: Int
    let duration: MissionDuration
    let createdDate: Date
    let expiryDate: Date?
    var isCompleted: Bool
    var completionDate: Date?
    
    var progressPercentage: Double {
        guard targetValue > 0 else { return 0 }
        return min(1.0, Double(currentProgress) / Double(targetValue))
    }
    
    var isExpired: Bool {
        guard let expiryDate = expiryDate else { return false }
        return Date() > expiryDate
    }
    
    var isActive: Bool {
        return !isCompleted && !isExpired
    }
    
    init(
        id: UUID = UUID(),
        title: String,
        description: String,
        type: MissionType,
        targetValue: Int,
        currentProgress: Int = 0,
        kibbleReward: Int,
        duration: MissionDuration,
        createdDate: Date = Date(),
        expiryDate: Date? = nil,
        isCompleted: Bool = false,
        completionDate: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.type = type
        self.targetValue = targetValue
        self.currentProgress = currentProgress
        self.kibbleReward = kibbleReward
        self.duration = duration
        self.createdDate = createdDate
        self.expiryDate = expiryDate ?? duration.calculateExpiryDate(from: createdDate)
        self.isCompleted = isCompleted
        self.completionDate = completionDate
    }
    
    mutating func updateProgress(_ newProgress: Int) {
        currentProgress = min(targetValue, newProgress)
        if currentProgress >= targetValue && !isCompleted {
            complete()
        }
    }
    
    mutating func complete() {
        isCompleted = true
        completionDate = Date()
        currentProgress = targetValue
    }
}

enum MissionType: String, CaseIterable, Codable {
    case screenTimeUnder = "screen_time_under"
    case screenTimeFree = "screen_time_free"
    case consecutiveDays = "consecutive_days"
    case feedPuppy = "feed_puppy"
    case playWithPuppy = "play_with_puppy"
    case maintainHappiness = "maintain_happiness"
    case checkInDaily = "check_in_daily"
    
    var displayName: String {
        switch self {
        case .screenTimeUnder: return "Screen Time Goal"
        case .screenTimeFree: return "Screen-Free Time"
        case .consecutiveDays: return "Streak"
        case .feedPuppy: return "Feed Puppy"
        case .playWithPuppy: return "Play Time"
        case .maintainHappiness: return "Happy Puppy"
        case .checkInDaily: return "Daily Check-in"
        }
    }
    
    var iconName: String {
        switch self {
        case .screenTimeUnder: return "timer"
        case .screenTimeFree: return "moon.zzz.fill"
        case .consecutiveDays: return "flame.fill"
        case .feedPuppy: return "heart.fill"
        case .playWithPuppy: return "tennisball.fill"
        case .maintainHappiness: return "face.smiling.fill"
        case .checkInDaily: return "checkmark.circle.fill"
        }
    }
}

enum MissionDuration: String, CaseIterable, Codable {
    case daily = "daily"
    case weekly = "weekly"
    case monthly = "monthly"
    case custom = "custom"
    
    var displayName: String {
        switch self {
        case .daily: return "Daily"
        case .weekly: return "Weekly"
        case .monthly: return "Monthly"
        case .custom: return "Custom"
        }
    }
    
    func calculateExpiryDate(from startDate: Date) -> Date {
        let calendar = Calendar.current
        switch self {
        case .daily:
            return calendar.date(byAdding: .day, value: 1, to: startDate) ?? startDate
        case .weekly:
            return calendar.date(byAdding: .weekOfYear, value: 1, to: startDate) ?? startDate
        case .monthly:
            return calendar.date(byAdding: .month, value: 1, to: startDate) ?? startDate
        case .custom:
            return startDate // Should be set manually
        }
    }
}