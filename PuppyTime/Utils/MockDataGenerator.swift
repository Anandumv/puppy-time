import Foundation

/// Mock data generator for testing and development
struct MockDataGenerator {
    
    // MARK: - User Profile Generation
    
    static func createMockUserProfile() -> UserProfile {
        let profile = UserProfile(
            username: "PuppyLover123",
            email: "user@puppytime.app",
            avatarURL: nil,
            createdAt: Calendar.current.date(byAdding: .day, value: -30, to: Date()) ?? Date(),
            lastActiveDate: Date(),
            kibbleBalance: createMockKibbleBalance(),
            currentStreak: 5,
            longestStreak: 12,
            daysActive: 25,
            totalScreenTimeReduction: 15 * 3600, // 15 hours saved
            puppyState: createMockPuppyState(),
            puppyName: "Buddy",
            puppyCustomization: createMockPuppyCustomization(),
            activeMissions: createMockActiveMissions(),
            completedMissions: createMockCompletedMissions(),
            purchasedItems: createMockPurchasedItems(),
            unlockedAchievements: createMockUnlockedAchievements(),
            screenTimeHistory: createMockScreenTimeHistory(),
            emotionHistory: createMockEmotionHistory(),
            weeklyGoals: createMockWeeklyGoals(),
            preferences: createMockUserPreferences()
        )
        
        return profile
    }
    
    static func createMockKibbleBalance() -> KibbleBalance {
        var balance = KibbleBalance(
            totalEarned: 850,
            currentBalance: 320,
            totalSpent: 530
        )
        
        // Add daily earnings for the past week
        let calendar = Calendar.current
        for i in 0..<7 {
            if let date = calendar.date(byAdding: .day, value: -i, to: Date()) {
                let dailyKey = calendar.startOfDay(for: date)
                balance.dailyEarnings[dailyKey] = Int.random(in: 20...80)
            }
        }
        
        return balance
    }
    
    static func createMockPuppyState() -> PuppyState {
        return PuppyState(
            emotion: .happy,
            happiness: 75.0,
            energy: 60.0,
            hunger: 30.0,
            health: 90.0,
            lastFed: Calendar.current.date(byAdding: .hour, value: -2, to: Date()),
            lastPlayed: Calendar.current.date(byAdding: .hour, value: -1, to: Date()),
            createdAt: Calendar.current.date(byAdding: .day, value: -30, to: Date()) ?? Date(),
            updatedAt: Date(),
            screenTimeImpact: .positive
        )
    }
    
    static func createMockPuppyCustomization() -> PuppyCustomization {
        return PuppyCustomization(
            breed: .golden,
            primaryColor: "#D2691E",
            secondaryColor: "#FFFFFF",
            accessories: ["red_collar", "blue_bandana"],
            background: "park_scene",
            size: .medium
        )
    }
    
    // MARK: - Mission Generation
    
    static func createMockActiveMissions() -> [Mission] {
        return [
            Mission(
                title: "Stay Under 2 Hours",
                description: "Keep your screen time under 2 hours today",
                type: .screenTimeUnder,
                targetValue: 1,
                currentProgress: 0,
                kibbleReward: 50,
                duration: .daily
            ),
            Mission(
                title: "Week Streak",
                description: "Maintain healthy habits for 7 days",
                type: .consecutiveDays,
                targetValue: 7,
                currentProgress: 5,
                kibbleReward: 100,
                duration: .weekly
            ),
            Mission(
                title: "Happy Puppy",
                description: "Keep your puppy happy for 24 hours",
                type: .maintainHappiness,
                targetValue: 24,
                currentProgress: 18,
                kibbleReward: 60,
                duration: .daily
            ),
            Mission(
                title: "Play Time",
                description: "Play with your puppy 3 times today",
                type: .playWithPuppy,
                targetValue: 3,
                currentProgress: 2,
                kibbleReward: 40,
                duration: .daily
            ),
            Mission(
                title: "Daily Check-in",
                description: "Check in for 5 consecutive days",
                type: .checkInDaily,
                targetValue: 5,
                currentProgress: 5,
                kibbleReward: 75,
                duration: .weekly,
                isCompleted: true
            )
        ]
    }
    
    static func createMockCompletedMissions() -> [UUID] {
        // Generate some completed mission UUIDs
        return Array(0..<15).map { _ in UUID() }
    }
    
    // MARK: - Reward Items
    
    static func createMockPurchasedItems() -> [UUID] {
        // Generate some purchased item UUIDs
        return Array(0..<8).map { _ in UUID() }
    }
    
    static func createMockRewardItems() -> [RewardItem] {
        return [
            // Accessories
            RewardItem(
                name: "Golden Crown",
                description: "A majestic crown for your royal puppy",
                cost: 150,
                category: .accessories,
                rarity: .epic,
                imageName: "crown_gold",
                unlockRequirement: .streakDays(10)
            ),
            RewardItem(
                name: "Cute Bow Tie",
                description: "A stylish red bow tie",
                cost: 50,
                category: .accessories,
                rarity: .common,
                imageName: "bowtie_red"
            ),
            RewardItem(
                name: "Superhero Cape",
                description: "Transform your puppy into a superhero!",
                cost: 120,
                category: .accessories,
                rarity: .rare,
                imageName: "cape_blue"
            ),
            
            // Toys
            RewardItem(
                name: "Tennis Ball",
                description: "Classic tennis ball for fetch",
                cost: 25,
                category: .toys,
                rarity: .common,
                imageName: "tennis_ball"
            ),
            RewardItem(
                name: "Squeaky Duck",
                description: "A rubber duck that squeaks",
                cost: 40,
                category: .toys,
                rarity: .uncommon,
                imageName: "duck_yellow"
            ),
            RewardItem(
                name: "Flying Frisbee",
                description: "Professional frisbee for active play",
                cost: 75,
                category: .toys,
                rarity: .rare,
                imageName: "frisbee_blue"
            ),
            
            // Treats
            RewardItem(
                name: "Tasty Bone",
                description: "A delicious bone treat",
                cost: 20,
                category: .treats,
                rarity: .common,
                imageName: "bone_treat"
            ),
            RewardItem(
                name: "Premium Kibble",
                description: "High-quality kibble that boosts happiness",
                cost: 35,
                category: .treats,
                rarity: .uncommon,
                imageName: "kibble_premium"
            ),
            RewardItem(
                name: "Birthday Cake",
                description: "Special cake for celebrations",
                cost: 80,
                category: .treats,
                rarity: .rare,
                imageName: "cake_birthday"
            ),
            
            // Backgrounds
            RewardItem(
                name: "Beach Paradise",
                description: "Sandy beaches and ocean waves",
                cost: 90,
                category: .backgrounds,
                rarity: .uncommon,
                imageName: "bg_beach"
            ),
            RewardItem(
                name: "Mountain Vista",
                description: "Breathtaking mountain scenery",
                cost: 110,
                category: .backgrounds,
                rarity: .rare,
                imageName: "bg_mountain"
            ),
            RewardItem(
                name: "Space Adventure",
                description: "Explore the cosmos with your puppy",
                cost: 200,
                category: .backgrounds,
                rarity: .legendary,
                imageName: "bg_space",
                unlockRequirement: .totalKibbleEarned(1000)
            ),
            
            // Customization
            RewardItem(
                name: "Rainbow Colors",
                description: "Unlock rainbow color options",
                cost: 100,
                category: .customization,
                rarity: .rare,
                imageName: "colors_rainbow"
            ),
            RewardItem(
                name: "Pattern Pack",
                description: "New patterns for your puppy's coat",
                cost: 130,
                category: .customization,
                rarity: .epic,
                imageName: "patterns_pack"
            ),
            
            // Upgrades
            RewardItem(
                name: "Double Kibble Week",
                description: "Earn 2x Kibble for 7 days",
                cost: 250,
                category: .upgrades,
                rarity: .legendary,
                imageName: "upgrade_double_kibble",
                unlockRequirement: .missionsCompleted(20)
            ),
            RewardItem(
                name: "Happiness Boost",
                description: "Keeps your puppy happy longer",
                cost: 180,
                category: .upgrades,
                rarity: .epic,
                imageName: "upgrade_happy_boost",
                unlockRequirement: .daysActive(30)
            )
        ]
    }
    
    // MARK: - Achievements
    
    static func createMockUnlockedAchievements() -> [Achievement] {
        return [
            .firstDay,
            .firstMission,
            .hundredKibble,
            .weekStreak,
            .screenTimeGoal
        ]
    }
    
    // MARK: - Screen Time Data
    
    static func createMockScreenTimeHistory() -> [Date: ScreenTimeData] {
        var history: [Date: ScreenTimeData] = [:]
        let calendar = Calendar.current
        
        // Generate 30 days of screen time data
        for i in 0..<30 {
            if let date = calendar.date(byAdding: .day, value: -i, to: Date()) {
                let dateKey = calendar.startOfDay(for: date)
                history[dateKey] = createMockScreenTimeData(for: date)
            }
        }
        
        return history
    }
    
    static func createMockScreenTimeData(for date: Date) -> ScreenTimeData {
        let calendar = Calendar.current
        let dayOfWeek = calendar.component(.weekday, from: date)
        let isWeekend = dayOfWeek == 1 || dayOfWeek == 7
        let isToday = calendar.isDate(date, inSameDayAs: Date())
        
        // Generate realistic screen time
        let baseTime: TimeInterval
        if isWeekend {
            baseTime = TimeInterval.random(in: 2.5...4.5) * 3600 // 2.5-4.5 hours
        } else {
            baseTime = TimeInterval.random(in: 1.5...3.0) * 3600 // 1.5-3 hours
        }
        
        let screenTime = isToday ? baseTime * 0.7 : baseTime
        let pickupCount = Int.random(in: 25...70)
        
        // Generate category breakdown
        let socialTime = screenTime * Double.random(in: 0.2...0.4)
        let entertainmentTime = screenTime * Double.random(in: 0.15...0.3)
        let productivityTime = screenTime * Double.random(in: 0.1...0.25)
        let gamesTime = screenTime * Double.random(in: 0.05...0.2)
        let otherTime = screenTime - socialTime - entertainmentTime - productivityTime - gamesTime
        
        let categoryBreakdown: [AppCategory: TimeInterval] = [
            .social: socialTime,
            .entertainment: entertainmentTime,
            .productivity: productivityTime,
            .games: gamesTime,
            .other: max(0, otherTime)
        ]
        
        // Generate app usage data
        let appUsage = createMockAppUsage(categoryBreakdown: categoryBreakdown)
        
        let firstPickup = calendar.date(byAdding: .hour, value: Int.random(in: 7...9), to: calendar.startOfDay(for: date))
        let lastPutDown = isToday ? Date() : calendar.date(byAdding: .hour, value: Int.random(in: 21...23), to: calendar.startOfDay(for: date))
        
        return ScreenTimeData(
            date: date,
            totalScreenTime: screenTime,
            pickupCount: pickupCount,
            firstPickup: firstPickup,
            lastPutDown: lastPutDown,
            categoryBreakdown: categoryBreakdown,
            appUsage: appUsage
        )
    }
    
    static func createMockAppUsage(categoryBreakdown: [AppCategory: TimeInterval]) -> [AppUsageData] {
        let mockApps: [AppCategory: [(String, String)]] = [
            .social: [
                ("com.instagram.app", "Instagram"),
                ("com.twitter.twitter", "Twitter"),
                ("com.facebook.Facebook", "Facebook"),
                ("com.snapchat.snapchat", "Snapchat"),
                ("com.whatsapp.WhatsApp", "WhatsApp")
            ],
            .entertainment: [
                ("com.netflix.Netflix", "Netflix"),
                ("com.youtube.ios", "YouTube"),
                ("com.spotify.client", "Spotify"),
                ("com.disney.disneyplus", "Disney+"),
                ("com.amazon.aiv.AIVApp", "Prime Video")
            ],
            .productivity: [
                ("com.microsoft.Office.Word", "Microsoft Word"),
                ("com.apple.mail", "Mail"),
                ("com.slack.Slack", "Slack"),
                ("com.notion.NotionMobile", "Notion"),
                ("com.zoom.VideoMeetings", "Zoom")
            ],
            .games: [
                ("com.supercell.clashofclans", "Clash of Clans"),
                ("com.king.candycrushsaga", "Candy Crush"),
                ("com.miHoYo.GenshinImpact", "Genshin Impact"),
                ("com.roblox.robloxmobile", "Roblox"),
                ("com.mojang.minecraftpe", "Minecraft")
            ],
            .other: [
                ("com.apple.weather", "Weather"),
                ("com.apple.calculator", "Calculator"),
                ("com.apple.camera", "Camera"),
                ("com.apple.Maps", "Maps")
            ]
        ]
        
        var appUsage: [AppUsageData] = []
        
        for (category, totalTime) in categoryBreakdown {
            guard let apps = mockApps[category], totalTime > 0 else { continue }
            
            let numApps = Int.random(in: 1...min(3, apps.count))
            let selectedApps = apps.shuffled().prefix(numApps)
            var remainingTime = totalTime
            
            for (index, (bundleId, displayName)) in selectedApps.enumerated() {
                let appTime = index == selectedApps.count - 1 ?
                    remainingTime :
                    remainingTime * Double.random(in: 0.2...0.6)
                
                let usage = AppUsageData(
                    bundleIdentifier: bundleId,
                    displayName: displayName,
                    category: category,
                    totalTime: appTime,
                    openCount: Int.random(in: 1...12)
                )
                
                appUsage.append(usage)
                remainingTime -= appTime
            }
        }
        
        return appUsage.sorted { $0.totalTime > $1.totalTime }
    }
    
    // MARK: - Other Mock Data
    
    static func createMockEmotionHistory() -> [PuppyEmotion: Int] {
        return [
            .happy: 15,
            .playful: 8,
            .sleepy: 4,
            .sad: 2,
            .sick: 1
        ]
    }
    
    static func createMockWeeklyGoals() -> WeeklyGoals {
        return WeeklyGoals(
            screenTimeGoal: 2 * 3600, // 2 hours
            pickupGoal: 50,
            streakGoal: 7,
            kibbleGoal: 300
        )
    }
    
    static func createMockUserPreferences() -> UserPreferences {
        return UserPreferences(
            notificationsEnabled: true,
            reminderFrequency: .moderate,
            screenTimeGoalHours: 2.0,
            quietHours: QuietHours(
                startTime: Calendar.current.date(bySettingHour: 22, minute: 0, second: 0, of: Date()) ?? Date(),
                endTime: Calendar.current.date(bySettingHour: 7, minute: 0, second: 0, of: Date()) ?? Date(),
                enabled: true
            ),
            appIconStyle: .default,
            hapticFeedback: true,
            soundEffects: true,
            puppyAnimationSpeed: .normal
        )
    }
    
    // MARK: - Weekly Data
    
    static func createMockWeeklyData() -> WeeklyScreenTimeData {
        let calendar = Calendar.current
        let now = Date()
        let weekStart = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
        
        var dailyData: [ScreenTimeData] = []
        
        for i in 0..<7 {
            if let date = calendar.date(byAdding: .day, value: i, to: weekStart) {
                dailyData.append(createMockScreenTimeData(for: date))
            }
        }
        
        return WeeklyScreenTimeData(weekStartDate: weekStart, dailyData: dailyData)
    }
    
    // MARK: - Activity Items
    
    static func createMockRecentActivity() -> [ActivityItem] {
        let now = Date()
        
        return [
            ActivityItem(
                id: UUID(),
                type: .achievementUnlocked,
                title: "Achievement Unlocked",
                description: "Week Warrior - 7-day streak",
                timestamp: Calendar.current.date(byAdding: .hour, value: -2, to: now) ?? now,
                iconName: "trophy.fill"
            ),
            ActivityItem(
                id: UUID(),
                type: .missionCompleted,
                title: "Mission Completed",
                description: "Daily Check-in - Earned 30 Kibble",
                timestamp: Calendar.current.date(byAdding: .hour, value: -4, to: now) ?? now,
                iconName: "checkmark.circle.fill"
            ),
            ActivityItem(
                id: UUID(),
                type: .itemPurchased,
                title: "Item Purchased",
                description: "Bought Tennis Ball for 25 Kibble",
                timestamp: Calendar.current.date(byAdding: .day, value: -1, to: now) ?? now,
                iconName: "bag.fill"
            ),
            ActivityItem(
                id: UUID(),
                type: .streakMilestone,
                title: "Streak Milestone",
                description: "Reached 5-day streak!",
                timestamp: Calendar.current.date(byAdding: .day, value: -2, to: now) ?? now,
                iconName: "flame.fill"
            ),
            ActivityItem(
                id: UUID(),
                type: .goalReached,
                title: "Goal Reached",
                description: "Stayed under screen time goal",
                timestamp: Calendar.current.date(byAdding: .day, value: -3, to: now) ?? now,
                iconName: "target"
            )
        ]
    }
    
    // MARK: - Development Helper
    
    /// Setup mock data for development/testing
    static func setupMockDataForDevelopment() async {
        // This would typically save mock data to local storage
        // for development and testing purposes
        let mockProfile = createMockUserProfile()
        
        // Save to local storage
        await LocalDataManager.shared.saveUserProfile(mockProfile)
        
        // Save mock screen time data
        for (_, screenTimeData) in mockProfile.screenTimeHistory {
            await LocalDataManager.shared.saveScreenTimeData(screenTimeData)
        }
        
        // Save mock missions
        await LocalDataManager.shared.saveMissions(mockProfile.activeMissions)
        
        // Save mock reward items
        let mockItems = createMockRewardItems()
        await LocalDataManager.shared.saveRewardItems(mockItems)
        
        print("Mock data setup completed for development")
    }
}