import Foundation

/// Represents the emotional and physical state of the virtual puppy with enhanced Brainrot-style features
struct PuppyState: Codable, Equatable {
    let id: UUID
    var emotion: PuppyEmotion
    var happiness: Double // 0.0 to 100.0
    var energy: Double // 0.0 to 100.0
    var hunger: Double // 0.0 to 100.0 (higher = more hungry)
    var health: Double // 0.0 to 100.0
    var lastFed: Date?
    var lastPlayed: Date?
    var createdAt: Date
    var updatedAt: Date
    
    /// Current screen time impact on puppy state
    var screenTimeImpact: ScreenTimeImpact
    
    /// Enhanced animation state system
    var currentAnimationType: PuppyAnimationType
    var animationTempo: AnimationTempo
    var currentTrick: TrickType?
    var reactionState: ReactionType?
    
    /// Brainrot-style interaction tracking
    var brainRotAllowance: TimeInterval // Daily screen time allowance
    var usedAllowance: TimeInterval // How much has been used today
    var streakCount: Int // Consecutive days of meeting goals
    var lastStreakDate: Date?
    var availableChewToys: Int
    var tricksMastered: Set<TrickType>
    var achievementsUnlocked: Set<Achievement>
    
    /// Enhanced stats for richer interactions
    var attention: Double // 0.0 to 100.0 - how much attention puppy needs
    var excitement: Double // 0.0 to 100.0 - current excitement level
    var trust: Double // 0.0 to 100.0 - trust in the user
    var playfulness: Double // 0.0 to 100.0 - desire to play and learn tricks
    
    init(
        id: UUID = UUID(),
        emotion: PuppyEmotion = .happy,
        happiness: Double = 80.0,
        energy: Double = 90.0,
        hunger: Double = 20.0,
        health: Double = 100.0,
        lastFed: Date? = nil,
        lastPlayed: Date? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        screenTimeImpact: ScreenTimeImpact = .neutral,
        currentAnimationType: PuppyAnimationType = .idle,
        animationTempo: AnimationTempo = .normal,
        currentTrick: TrickType? = nil,
        reactionState: ReactionType? = nil,
        brainRotAllowance: TimeInterval = 7200, // 2 hours default
        usedAllowance: TimeInterval = 0,
        streakCount: Int = 0,
        lastStreakDate: Date? = nil,
        availableChewToys: Int = 4,
        tricksMastered: Set<TrickType> = [],
        achievementsUnlocked: Set<Achievement> = [],
        attention: Double = 50.0,
        excitement: Double = 60.0,
        trust: Double = 70.0,
        playfulness: Double = 80.0
    ) {
        self.id = id
        self.emotion = emotion
        self.happiness = happiness
        self.energy = energy
        self.hunger = hunger
        self.health = health
        self.lastFed = lastFed
        self.lastPlayed = lastPlayed
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.screenTimeImpact = screenTimeImpact
        self.currentAnimationType = currentAnimationType
        self.animationTempo = animationTempo
        self.currentTrick = currentTrick
        self.reactionState = reactionState
        self.brainRotAllowance = brainRotAllowance
        self.usedAllowance = usedAllowance
        self.streakCount = streakCount
        self.lastStreakDate = lastStreakDate
        self.availableChewToys = availableChewToys
        self.tricksMastered = tricksMastered
        self.achievementsUnlocked = achievementsUnlocked
        self.attention = attention
        self.excitement = excitement
        self.trust = trust
        self.playfulness = playfulness
    }
    
    /// Updates puppy state based on screen time data
    mutating func updateFromScreenTime(_ screenTimeData: ScreenTimeData) {
        let impact = calculateScreenTimeImpact(screenTimeData)
        self.screenTimeImpact = impact
        
        // Apply screen time effects to puppy stats
        switch impact {
        case .positive:
            happiness = min(100.0, happiness + 5.0)
            health = min(100.0, health + 2.0)
            emotion = determineEmotion()
            
        case .negative:
            happiness = max(0.0, happiness - 8.0)
            health = max(0.0, health - 3.0)
            energy = max(0.0, energy - 5.0)
            emotion = determineEmotion()
            
        case .neutral:
            // Natural decay over time
            applyNaturalDecay()
        }
        
        self.updatedAt = Date()
    }
    
    /// Feeds the puppy, improving stats with enhanced feedback
    mutating func feed() {
        hunger = max(0.0, hunger - 30.0)
        happiness = min(100.0, happiness + 10.0)
        health = min(100.0, health + 5.0)
        attention = max(0.0, attention - 15.0)
        trust = min(100.0, trust + 2.0)
        lastFed = Date()
        
        // Set animation and reaction states
        currentAnimationType = .eating
        reactionState = .contentment
        animationTempo = .normal
        
        emotion = determineEmotion()
        updatedAt = Date()
    }
    
    /// Plays with the puppy, improving stats with enhanced feedback
    mutating func play() {
        happiness = min(100.0, happiness + 15.0)
        energy = max(0.0, energy - 10.0)
        hunger = min(100.0, hunger + 5.0)
        excitement = min(100.0, excitement + 20.0)
        playfulness = min(100.0, playfulness + 10.0)
        trust = min(100.0, trust + 3.0)
        lastPlayed = Date()
        
        // Set animation and reaction states
        currentAnimationType = .playing
        reactionState = .celebration
        animationTempo = .excited
        
        emotion = determineEmotion()
        updatedAt = Date()
    }
    
    /// Perform a trick with the puppy
    mutating func performTrick(_ trick: TrickType) {
        guard playfulness > 30.0 && energy > 20.0 else { return }
        
        happiness = min(100.0, happiness + 25.0)
        excitement = min(100.0, excitement + 30.0)
        energy = max(0.0, energy - 15.0)
        trust = min(100.0, trust + 5.0)
        
        // Add trick to mastered set if not already there
        tricksMastered.insert(trick)
        
        // Set animation states
        currentAnimationType = .trick(trick)
        currentTrick = trick
        reactionState = .celebration
        animationTempo = .victory
        
        emotion = determineEmotion()
        updatedAt = Date()
    }
    
    /// Update allowance usage and check for violations
    mutating func updateAllowanceUsage(_ newUsage: TimeInterval) -> AllowanceStatus {
        usedAllowance = newUsage
        
        let remainingAllowance = brainRotAllowance - usedAllowance
        let usagePercentage = usedAllowance / brainRotAllowance
        
        // Update puppy stats based on usage
        if usagePercentage <= 0.8 {
            // Good usage - positive effects
            happiness = min(100.0, happiness + 2.0)
            health = min(100.0, health + 1.0)
            trust = min(100.0, trust + 1.0)
            reactionState = .contentment
            return .withinLimits
        } else if usagePercentage <= 1.0 {
            // Close to limit - warning effects
            attention = min(100.0, attention + 10.0)
            excitement = max(0.0, excitement - 5.0)
            reactionState = .surprise
            animationTempo = .negative
            return .approaching
        } else {
            // Over limit - negative effects
            happiness = max(0.0, happiness - 10.0)
            health = max(0.0, health - 5.0)
            trust = max(0.0, trust - 3.0)
            attention = min(100.0, attention + 20.0)
            availableChewToys = max(0, availableChewToys - 1)
            reactionState = .disappointment
            animationTempo = .negative
            emotion = determineEmotion()
            return .exceeded
        }
    }
    
    /// Update streak count and reward achievements
    mutating func updateStreak(metGoal: Bool) {
        let today = Calendar.current.startOfDay(for: Date())
        
        if metGoal {
            // Check if this is a consecutive day
            if let lastStreak = lastStreakDate,
               Calendar.current.isDate(lastStreak, inSameDayAs: Calendar.current.date(byAdding: .day, value: -1, to: today) ?? Date()) {
                streakCount += 1
            } else {
                streakCount = 1
            }
            
            lastStreakDate = today
            
            // Reward based on streak
            let streakReward = calculateStreakReward()
            happiness = min(100.0, happiness + streakReward.happiness)
            trust = min(100.0, trust + streakReward.trust)
            availableChewToys += streakReward.chewToys
            
            // Add achievements
            if let achievement = checkForAchievement() {
                achievementsUnlocked.insert(achievement)
            }
            
            // Special animation for streaks
            if streakCount >= 3 {
                reactionState = .celebration
                animationTempo = .victory
            }
        } else {
            // Reset streak
            streakCount = 0
            lastStreakDate = nil
        }
        
        updatedAt = Date()
    }
    
    /// Calculate reward for current streak
    private func calculateStreakReward() -> StreakReward {
        let baseHappiness = 5.0
        let baseTrust = 2.0
        let baseChewToys = 1
        
        let multiplier = min(Double(streakCount) * 0.5, 3.0) // Cap at 3x multiplier
        
        return StreakReward(
            happiness: baseHappiness * multiplier,
            trust: baseTrust * multiplier,
            chewToys: baseChewToys + (streakCount / 3) // Extra toy every 3 days
        )
    }
    
    /// Check for new achievements
    private func checkForAchievement() -> Achievement? {
        // First streak achievement
        if streakCount == 3 && !achievementsUnlocked.contains(.firstStreak) {
            return .firstStreak
        }
        
        // Week streak achievement
        if streakCount == 7 && !achievementsUnlocked.contains(.weekStreak) {
            return .weekStreak
        }
        
        // Master tricks achievement
        if tricksMastered.count >= 3 && !achievementsUnlocked.contains(.trickMaster) {
            return .trickMaster
        }
        
        // High trust achievement
        if trust >= 90.0 && !achievementsUnlocked.contains(.trustedFriend) {
            return .trustedFriend
        }
        
        return nil
    }
    
    /// Applies natural stat decay over time
    private mutating func applyNaturalDecay() {
        let timeSinceUpdate = Date().timeIntervalSince(updatedAt)
        let hoursSinceUpdate = timeSinceUpdate / 3600.0
        
        // Natural decay rates per hour
        happiness = max(0.0, happiness - (hoursSinceUpdate * 2.0))
        energy = max(0.0, energy - (hoursSinceUpdate * 1.5))
        hunger = min(100.0, hunger + (hoursSinceUpdate * 3.0))
        health = max(0.0, health - (hoursSinceUpdate * 0.5))
        
        emotion = determineEmotion()
    }
    
    /// Determines puppy emotion based on current stats
    private func determineEmotion() -> PuppyEmotion {
        // Priority order: Sick -> Sleepy -> Sad -> Playful -> Happy
        
        if health < 30.0 || happiness < 20.0 {
            return .sick
        }
        
        if energy < 20.0 {
            return .sleepy
        }
        
        if happiness < 40.0 || hunger > 80.0 {
            return .sad
        }
        
        if energy > 70.0 && happiness > 60.0 && hunger < 50.0 {
            return .playful
        }
        
        return .happy
    }
    
    /// Calculates screen time impact based on usage patterns
    private func calculateScreenTimeImpact(_ screenTimeData: ScreenTimeData) -> ScreenTimeImpact {
        let dailyGoal = 2.0 // 2 hours daily goal
        let weeklyAverage = screenTimeData.weeklyAverage
        
        if weeklyAverage <= dailyGoal * 0.8 {
            return .positive
        } else if weeklyAverage > dailyGoal * 1.5 {
            return .negative
        } else {
            return .neutral
        }
    }
}

/// Enum representing different puppy emotions with associated animations
enum PuppyEmotion: String, CaseIterable, Codable {
    case happy = "happy"
    case sad = "sad"
    case sleepy = "sleepy"
    case sick = "sick"
    case playful = "playful"
    
    var displayName: String {
        switch self {
        case .happy: return "Happy"
        case .sad: return "Sad"
        case .sleepy: return "Sleepy"
        case .sick: return "Sick"
        case .playful: return "Playful"
        }
    }
    
    var description: String {
        switch self {
        case .happy: return "Your puppy is content and healthy!"
        case .sad: return "Your puppy needs attention and care."
        case .sleepy: return "Your puppy is tired and needs rest."
        case .sick: return "Your puppy isn't feeling well."
        case .playful: return "Your puppy is energetic and wants to play!"
        }
    }
    
    var animationName: String {
        return "puppy_\(rawValue)"
    }
    
    var primaryColor: String {
        switch self {
        case .happy: return "#4CAF50"
        case .sad: return "#2196F3"
        case .sleepy: return "#9C27B0"
        case .sick: return "#F44336"
        case .playful: return "#FF9800"
        }
    }
}

/// Impact of screen time on puppy wellbeing
enum ScreenTimeImpact: String, Codable {
    case positive = "positive"
    case neutral = "neutral"
    case negative = "negative"
    
    var displayName: String {
        switch self {
        case .positive: return "Great Job!"
        case .neutral: return "Keep Going"
        case .negative: return "Too Much Screen Time"
        }
    }
    
    var description: String {
        switch self {
        case .positive: return "Your healthy screen time habits are making your puppy happy!"
        case .neutral: return "Your screen time is okay, but there's room for improvement."
        case .negative: return "Excessive screen time is making your puppy sad. Try to reduce usage."
        }
    }
}

/// Animation types for different puppy behaviors
enum PuppyAnimationType: String, Codable, Equatable {
    case idle = "idle"
    case happy = "happy"
    case eating = "eating"
    case playing = "playing"
    case sleeping = "sleeping"
    case tailWag = "tail_wag"
    case transition = "transition"
    case trick = "trick"
    case reaction = "reaction"
}

/// Animation tempo for different states
enum AnimationTempo: String, Codable {
    case idle = "idle"       // 1 Hz (slow breathing)
    case normal = "normal"   // Standard speed
    case victory = "victory" // 2 Hz
    case negative = "negative" // Half-speed for sadness
    case excited = "excited" // Fast movements
}

/// Trick types for streak rewards
enum TrickType: String, CaseIterable, Codable, Hashable {
    case spin = "spin"
    case highFive = "high_five"
    case roll = "roll"
    case jump = "jump"
    case dance = "dance"
    case bow = "bow"
    
    var displayName: String {
        switch self {
        case .spin: return "Spin"
        case .highFive: return "High Five"
        case .roll: return "Roll Over"
        case .jump: return "Jump"
        case .dance: return "Dance"
        case .bow: return "Bow"
        }
    }
    
    var difficulty: Int {
        switch self {
        case .spin, .bow: return 1
        case .jump, .highFive: return 2
        case .roll, .dance: return 3
        }
    }
}

/// Reaction types for real-time feedback
enum ReactionType: String, CaseIterable, Codable {
    case kibbleDrop = "kibble_drop"
    case toyShatter = "toy_shatter"
    case celebration = "celebration"
    case disappointment = "disappointment"
    case surprise = "surprise"
    case contentment = "contentment"
}

/// Allowance status tracking
enum AllowanceStatus {
    case withinLimits
    case approaching
    case exceeded
    
    var message: String {
        switch self {
        case .withinLimits: return "Great job! You're managing your screen time well!"
        case .approaching: return "Watch out! You're getting close to your limit."
        case .exceeded: return "Oh no! You've exceeded your daily allowance."
        }
    }
}

/// Achievement system
enum Achievement: String, CaseIterable, Codable, Hashable {
    case firstStreak = "first_streak"
    case weekStreak = "week_streak"
    case trickMaster = "trick_master"
    case trustedFriend = "trusted_friend"
    case monthStreak = "month_streak"
    case perfectWeek = "perfect_week"
    
    var displayName: String {
        switch self {
        case .firstStreak: return "First Streak"
        case .weekStreak: return "Week Warrior"
        case .trickMaster: return "Trick Master"
        case .trustedFriend: return "Trusted Friend"
        case .monthStreak: return "Month Master"
        case .perfectWeek: return "Perfect Week"
        }
    }
    
    var description: String {
        switch self {
        case .firstStreak: return "Maintained a 3-day streak!"
        case .weekStreak: return "Completed a full week of healthy habits!"
        case .trickMaster: return "Taught your puppy 3 different tricks!"
        case .trustedFriend: return "Built maximum trust with your puppy!"
        case .monthStreak: return "Incredible! A full month of consistency!"
        case .perfectWeek: return "A perfect week with no allowance violations!"
        }
    }
    
    var icon: String {
        switch self {
        case .firstStreak: return "flame"
        case .weekStreak: return "star.circle"
        case .trickMaster: return "graduation.cap"
        case .trustedFriend: return "heart.circle"
        case .monthStreak: return "crown"
        case .perfectWeek: return "diamond"
        }
    }
}

/// Streak reward structure
struct StreakReward {
    let happiness: Double
    let trust: Double
    let chewToys: Int
}