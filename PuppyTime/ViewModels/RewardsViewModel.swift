import Foundation
import Combine

/// ViewModel for managing rewards, missions, and shop
@MainActor
class RewardsViewModel: ObservableObject {
    @Published var kibbleBalance: KibbleBalance = KibbleBalance()
    @Published var activeMissions: [Mission] = []
    @Published var availableItems: [RewardItem] = []
    @Published var purchasedItems: [RewardItem] = []
    @Published var selectedCategory: RewardCategory = .accessories
    @Published var isLoading = false
    @Published var error: String?
    @Published var showingPurchaseSuccess = false
    @Published var lastPurchasedItem: RewardItem?
    
    private var cancellables = Set<AnyCancellable>()
    private let firebaseService = FirebaseService.shared
    private let notificationService = NotificationService.shared
    
    init() {
        setupMockData()
        loadRewardsData()
    }
    
    // MARK: - Public Methods
    
    /// Load rewards data from storage
    func loadRewardsData() {
        Task {
            await refreshData()
        }
    }
    
    /// Refresh all rewards data
    func refreshData() async {
        isLoading = true
        error = nil
        
        do {
            if let profile = try await firebaseService.loadUserProfile() {
                kibbleBalance = profile.kibbleBalance
                activeMissions = profile.activeMissions
                
                // Update purchased items status
                updatePurchasedItemsStatus(purchasedItemIds: profile.purchasedItems)
            }
        } catch {
            self.error = "Failed to load rewards data: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    /// Purchase an item with Kibble
    func purchaseItem(_ item: RewardItem) async -> Bool {
        guard kibbleBalance.currentBalance >= item.cost else {
            error = "Not enough Kibble! You need \(item.cost) Kibble but only have \(kibbleBalance.currentBalance)."
            return false
        }
        
        // Check unlock requirements
        if let profile = try? await firebaseService.loadUserProfile(),
           !item.canUnlock(with: profile) {
            error = "Item is locked. \(item.unlockRequirement?.description ?? "")"
            return false
        }
        
        isLoading = true
        
        do {
            // Update balance
            guard kibbleBalance.spendKibble(item.cost) else {
                error = "Failed to spend Kibble"
                isLoading = false
                return false
            }
            
            // Mark item as purchased
            if let index = availableItems.firstIndex(where: { $0.id == item.id }) {
                availableItems[index].purchase()
                purchasedItems.append(availableItems[index])
            }
            
            // Save to profile
            if var profile = try await firebaseService.loadUserProfile() {
                profile.kibbleBalance = kibbleBalance
                profile.purchasedItems.append(item.id)
                try await firebaseService.saveUserProfile(profile)
            }
            
            // Show success feedback
            lastPurchasedItem = item
            showingPurchaseSuccess = true
            
            // Hide success after delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                self.showingPurchaseSuccess = false
            }
            
            isLoading = false
            return true
            
        } catch {
            self.error = "Failed to purchase item: \(error.localizedDescription)"
            isLoading = false
            return false
        }
    }
    
    /// Complete a mission
    func completeMission(_ mission: Mission) async {
        guard !mission.isCompleted else { return }
        
        isLoading = true
        
        do {
            // Update mission status
            if let index = activeMissions.firstIndex(where: { $0.id == mission.id }) {
                activeMissions[index].complete()
                
                // Award Kibble
                kibbleBalance.addKibble(mission.kibbleReward, reason: .missionComplete)
                
                // Save to profile
                if var profile = try await firebaseService.loadUserProfile() {
                    profile.kibbleBalance = kibbleBalance
                    profile.completedMissions.append(mission.id)
                    profile.activeMissions = activeMissions
                    try await firebaseService.saveUserProfile(profile)
                }
                
                // Show celebration notification
                notificationService.scheduleMissionCelebration(
                    mission: mission,
                    kibbleEarned: mission.kibbleReward
                )
                
                // Generate new missions
                await generateNewMissions()
            }
        } catch {
            self.error = "Failed to complete mission: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    /// Check mission progress and update
    func updateMissionProgress() async {
        guard let profile = try? await firebaseService.loadUserProfile() else { return }
        
        var hasUpdates = false
        
        for (index, mission) in activeMissions.enumerated() {
            if !mission.isCompleted {
                let newProgress = calculateMissionProgress(mission, profile: profile)
                
                if newProgress != mission.currentProgress {
                    activeMissions[index].updateProgress(newProgress)
                    hasUpdates = true
                    
                    // Check if mission is now complete
                    if activeMissions[index].isCompleted {
                        await completeMission(activeMissions[index])
                    }
                }
            }
        }
        
        // Save updated missions if there were changes
        if hasUpdates {
            do {
                var updatedProfile = profile
                updatedProfile.activeMissions = activeMissions
                try await firebaseService.saveUserProfile(updatedProfile)
            } catch {
                print("Failed to save mission progress: \(error)")
            }
        }
    }
    
    /// Filter items by category
    func getItemsForCategory(_ category: RewardCategory) -> [RewardItem] {
        return availableItems.filter { $0.category == category && !$0.isPurchased }
    }
    
    /// Get purchased items for category
    func getPurchasedItemsForCategory(_ category: RewardCategory) -> [RewardItem] {
        return purchasedItems.filter { $0.category == category }
    }
    
    // MARK: - Private Methods
    
    private func updatePurchasedItemsStatus(purchasedItemIds: [UUID]) {
        for index in availableItems.indices {
            if purchasedItemIds.contains(availableItems[index].id) {
                availableItems[index].purchase()
                if !purchasedItems.contains(where: { $0.id == availableItems[index].id }) {
                    purchasedItems.append(availableItems[index])
                }
            }
        }
    }
    
    private func calculateMissionProgress(_ mission: Mission, profile: UserProfile) -> Int {
        switch mission.type {
        case .screenTimeUnder:
            // Check if user stayed under screen time goal today
            let today = Calendar.current.startOfDay(for: Date())
            if let todayData = profile.screenTimeHistory[today],
               todayData.isWithinHealthyRange {
                return 1
            }
            return 0
            
        case .screenTimeFree:
            // Count hours of no screen time (simplified)
            return Int(mission.targetValue * 0.3) // Mock progress
            
        case .consecutiveDays:
            return profile.currentStreak
            
        case .feedPuppy:
            // Count feeding actions (would need to track this)
            return mission.currentProgress + (profile.puppyState.lastFed != nil ? 1 : 0)
            
        case .playWithPuppy:
            // Count play actions (would need to track this)
            return mission.currentProgress + (profile.puppyState.lastPlayed != nil ? 1 : 0)
            
        case .maintainHappiness:
            // Check if puppy happiness is above threshold
            return profile.puppyState.happiness > 60 ? mission.currentProgress + 1 : 0
            
        case .checkInDaily:
            return profile.daysActive
        }
    }
    
    private func generateNewMissions() async {
        // Generate 1-2 new missions to replace completed ones
        let newMissions = createDailyMissions()
        
        // Add new missions if we have less than 5 active
        let availableSlots = 5 - activeMissions.filter { !$0.isCompleted }.count
        
        for i in 0..<min(availableSlots, newMissions.count) {
            activeMissions.append(newMissions[i])
        }
        
        // Save updated missions
        do {
            if var profile = try await firebaseService.loadUserProfile() {
                profile.activeMissions = activeMissions
                try await firebaseService.saveUserProfile(profile)
            }
        } catch {
            print("Failed to save new missions: \(error)")
        }
    }
    
    private func createDailyMissions() -> [Mission] {
        let missionTemplates: [(MissionType, String, String, Int, Int)] = [
            (.screenTimeUnder, "Stay Under Goal", "Keep your screen time under 2 hours today", 1, 50),
            (.consecutiveDays, "Build a Streak", "Maintain healthy habits for 3 days in a row", 3, 75),
            (.feedPuppy, "Feed Your Puppy", "Feed your puppy 2 times today", 2, 30),
            (.playWithPuppy, "Playtime", "Play with your puppy 3 times today", 3, 40),
            (.maintainHappiness, "Happy Puppy", "Keep your puppy happy for 24 hours", 24, 60),
            (.checkInDaily, "Daily Visitor", "Check in for 5 consecutive days", 5, 100)
        ]
        
        let selectedTemplates = missionTemplates.shuffled().prefix(2)
        
        return selectedTemplates.map { template in
            Mission(
                title: template.1,
                description: template.2,
                type: template.0,
                targetValue: template.3,
                kibbleReward: template.4,
                duration: .daily
            )
        }
    }
    
    private func setupMockData() {
        // Create mock reward items
        availableItems = createMockRewardItems()
    }
    
    private func createMockRewardItems() -> [RewardItem] {
        var items: [RewardItem] = []
        
        // Accessories
        items.append(contentsOf: [
            RewardItem(
                name: "Royal Crown",
                description: "A golden crown fit for a royal puppy",
                cost: 100,
                category: .accessories,
                rarity: .rare,
                imageName: "crown_gold"
            ),
            RewardItem(
                name: "Cute Bow Tie",
                description: "A stylish bow tie for special occasions",
                cost: 50,
                category: .accessories,
                rarity: .common,
                imageName: "bowtie_red"
            ),
            RewardItem(
                name: "Super Cape",
                description: "Transform your puppy into a superhero!",
                cost: 150,
                category: .accessories,
                rarity: .epic,
                imageName: "cape_blue",
                unlockRequirement: .streakDays(7)
            )
        ])
        
        // Toys
        items.append(contentsOf: [
            RewardItem(
                name: "Tennis Ball",
                description: "A classic tennis ball for endless fun",
                cost: 25,
                category: .toys,
                rarity: .common,
                imageName: "tennis_ball"
            ),
            RewardItem(
                name: "Squeaky Duck",
                description: "A rubber duck that squeaks with joy",
                cost: 40,
                category: .toys,
                rarity: .uncommon,
                imageName: "duck_yellow"
            ),
            RewardItem(
                name: "Frisbee Deluxe",
                description: "Professional frisbee for active play",
                cost: 75,
                category: .toys,
                rarity: .rare,
                imageName: "frisbee_blue"
            )
        ])
        
        // Treats
        items.append(contentsOf: [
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
            )
        ])
        
        // Backgrounds
        items.append(contentsOf: [
            RewardItem(
                name: "Beach Paradise",
                description: "Sandy beaches and ocean waves",
                cost: 60,
                category: .backgrounds,
                rarity: .uncommon,
                imageName: "bg_beach"
            ),
            RewardItem(
                name: "Mountain Vista",
                description: "Majestic mountain scenery",
                cost: 70,
                category: .backgrounds,
                rarity: .uncommon,
                imageName: "bg_mountain"
            ),
            RewardItem(
                name: "Space Adventure",
                description: "Explore the cosmos with your puppy",
                cost: 120,
                category: .backgrounds,
                rarity: .epic,
                imageName: "bg_space",
                unlockRequirement: .totalKibbleEarned(500)
            )
        ])
        
        // Customization
        items.append(contentsOf: [
            RewardItem(
                name: "Color Palette",
                description: "Unlock new color options for your puppy",
                cost: 90,
                category: .customization,
                rarity: .rare,
                imageName: "palette_colors"
            ),
            RewardItem(
                name: "Pattern Pack",
                description: "New patterns for your puppy's coat",
                cost: 110,
                category: .customization,
                rarity: .rare,
                imageName: "patterns_pack"
            )
        ])
        
        // Upgrades
        items.append(contentsOf: [
            RewardItem(
                name: "Double Kibble",
                description: "Earn 2x Kibble for the next week",
                cost: 200,
                category: .upgrades,
                rarity: .legendary,
                imageName: "upgrade_double_kibble",
                unlockRequirement: .missionsCompleted(10)
            ),
            RewardItem(
                name: "Happy Boost",
                description: "Keeps your puppy happy longer",
                cost: 150,
                category: .upgrades,
                rarity: .epic,
                imageName: "upgrade_happy_boost",
                unlockRequirement: .daysActive(14)
            )
        ])
        
        return items
    }
}