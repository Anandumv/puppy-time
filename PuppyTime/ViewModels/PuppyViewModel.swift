import Foundation
import Combine

/// ViewModel for managing puppy state and interactions
@MainActor
class PuppyViewModel: ObservableObject {
    @Published var puppyState = PuppyState()
    @Published var isAnimating = false
    @Published var currentAnimation = ""
    @Published var showInteractionButton = true
    @Published var lastInteractionTime: Date?
    @Published var puppyMessage = ""
    @Published var isLoading = false
    @Published var error: String?
    
    private var cancellables = Set<AnyCancellable>()
    private var updateTimer: Timer?
    private let firebaseService = FirebaseService.shared
    private let screenTimeService = ScreenTimeService.shared
    private let notificationService = NotificationService.shared
    
    init() {
        setupSubscriptions()
        startAnimationCycle()
    }
    
    deinit {
        updateTimer?.invalidate()
        cancellables.removeAll()
    }
    
    // MARK: - Public Methods
    
    /// Start periodic updates for puppy state
    func startPeriodicUpdates() async {
        updateTimer = Timer.scheduledTimer(withTimeInterval: 300, repeats: true) { [weak self] _ in
            Task { @MainActor in
                await self?.updatePuppyState()
            }
        }
        
        // Initial update
        await updatePuppyState()
    }
    
    /// Feed the puppy
    func feedPuppy() async {
        guard canInteractWithPuppy() else { return }
        
        puppyState.feed()
        lastInteractionTime = Date()
        
        // Update UI
        updatePuppyMessage()
        triggerFeedAnimation()
        
        // Save state
        await savePuppyState()
        
        // Schedule next reminder
        scheduleNextReminder()
    }
    
    /// Play with the puppy
    func playWithPuppy() async {
        guard canInteractWithPuppy() else { return }
        
        puppyState.play()
        lastInteractionTime = Date()
        
        // Update UI
        updatePuppyMessage()
        triggerPlayAnimation()
        
        // Save state
        await savePuppyState()
        
        // Schedule next reminder
        scheduleNextReminder()
    }
    
    /// Update puppy state based on screen time data
    func updateFromScreenTime(_ screenTimeData: ScreenTimeData) async {
        let previousEmotion = puppyState.emotion
        
        puppyState.updateFromScreenTime(screenTimeData)
        
        // Trigger appropriate animation if emotion changed
        if puppyState.emotion != previousEmotion {
            triggerEmotionChangeAnimation()
        }
        
        updatePuppyMessage()
        await savePuppyState()
        
        // Send notification if puppy needs attention
        if puppyState.emotion == .sad || puppyState.emotion == .sick {
            notificationService.schedulePuppyCareReminder(after: 1.0, emotion: puppyState.emotion)
        }
    }
    
    /// Load puppy state from storage
    func loadPuppyState() async {
        isLoading = true
        
        do {
            if let profile = try await firebaseService.loadUserProfile() {
                puppyState = profile.puppyState
                updatePuppyMessage()
                triggerIdleAnimation()
            }
        } catch {
            self.error = "Failed to load puppy state: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    // MARK: - Private Methods
    
    private func setupSubscriptions() {
        // Monitor screen time data changes
        screenTimeService.$currentScreenTimeData
            .compactMap { $0 }
            .sink { [weak self] screenTimeData in
                Task { @MainActor in
                    await self?.updateFromScreenTime(screenTimeData)
                }
            }
            .store(in: &cancellables)
    }
    
    private func updatePuppyState() async {
        // Apply natural decay over time
        let timeSinceUpdate = Date().timeIntervalSince(puppyState.updatedAt)
        
        if timeSinceUpdate > 3600 { // More than 1 hour
            let previousEmotion = puppyState.emotion
            puppyState.applyNaturalDecay()
            
            if puppyState.emotion != previousEmotion {
                triggerEmotionChangeAnimation()
            }
            
            updatePuppyMessage()
            await savePuppyState()
        }
    }
    
    private func savePuppyState() async {
        do {
            if var profile = try await firebaseService.loadUserProfile() {
                profile.puppyState = puppyState
                try await firebaseService.saveUserProfile(profile)
            }
        } catch {
            print("Failed to save puppy state: \(error)")
        }
    }
    
    private func canInteractWithPuppy() -> Bool {
        guard let lastInteraction = lastInteractionTime else { return true }
        
        // Allow interaction every 30 minutes
        let timeSinceLastInteraction = Date().timeIntervalSince(lastInteraction)
        return timeSinceLastInteraction > 1800 // 30 minutes
    }
    
    private func updatePuppyMessage() {
        switch puppyState.emotion {
        case .happy:
            puppyMessage = getHappyMessage()
        case .sad:
            puppyMessage = getSadMessage()
        case .sleepy:
            puppyMessage = getSleepyMessage()
        case .sick:
            puppyMessage = getSickMessage()
        case .playful:
            puppyMessage = getPlayfulMessage()
        }
    }
    
    private func getHappyMessage() -> String {
        let messages = [
            "I'm so happy! Thanks for taking good care of me! 🐕",
            "Woof! Your screen time habits are making me proud!",
            "Life is great when we balance screen time together!",
            "I love spending quality time with you! 💖"
        ]
        return messages.randomElement() ?? messages[0]
    }
    
    private func getSadMessage() -> String {
        let messages = [
            "I'm feeling a bit down... Maybe we could play together? 🥺",
            "Too much screen time is making me sad...",
            "I miss when we spent more time together!",
            "Could you take a break and play with me?"
        ]
        return messages.randomElement() ?? messages[0]
    }
    
    private func getSleepyMessage() -> String {
        let messages = [
            "I'm getting sleepy... Time for a digital sunset? 😴",
            "Yawn... Maybe it's time to put the devices away?",
            "I need some rest, and so do you!",
            "Let's both take a break and recharge! 💤"
        ]
        return messages.randomElement() ?? messages[0]
    }
    
    private func getSickMessage() -> String {
        let messages = [
            "I'm not feeling well... Too much screen time hurts! 🤒",
            "Excessive screen time is making me sick...",
            "I need you to reduce screen time to feel better!",
            "Please help me get healthy again!"
        ]
        return messages.randomElement() ?? messages[0]
    }
    
    private func getPlayfulMessage() -> String {
        let messages = [
            "I'm full of energy! Let's play together! 🎾",
            "Woof woof! I want to play and have fun!",
            "Your great screen time habits give me so much energy!",
            "Let's celebrate your healthy digital habits!"
        ]
        return messages.randomElement() ?? messages[0]
    }
    
    // MARK: - Animation Management
    
    private func startAnimationCycle() {
        triggerIdleAnimation()
        
        Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                if !self?.isAnimating ?? true {
                    self?.triggerIdleAnimation()
                }
            }
        }
    }
    
    private func triggerIdleAnimation() {
        let idleAnimations = getIdleAnimationsForEmotion()
        currentAnimation = idleAnimations.randomElement() ?? "idle"
        startAnimation()
    }
    
    private func triggerFeedAnimation() {
        currentAnimation = "feed_\(puppyState.emotion.rawValue)"
        startAnimation()
        
        // Return to idle after animation
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.triggerIdleAnimation()
        }
    }
    
    private func triggerPlayAnimation() {
        currentAnimation = "play_\(puppyState.emotion.rawValue)"
        startAnimation()
        
        // Return to idle after animation
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.triggerIdleAnimation()
        }
    }
    
    private func triggerEmotionChangeAnimation() {
        currentAnimation = "transition_to_\(puppyState.emotion.rawValue)"
        startAnimation()
        
        // Return to new emotion idle after animation
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.triggerIdleAnimation()
        }
    }
    
    private func startAnimation() {
        withAnimation(.easeInOut(duration: 0.5)) {
            isAnimating = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            withAnimation(.easeInOut(duration: 0.5)) {
                self.isAnimating = false
            }
        }
    }
    
    private func getIdleAnimationsForEmotion() -> [String] {
        switch puppyState.emotion {
        case .happy:
            return ["idle_happy", "tail_wag", "happy_bounce"]
        case .sad:
            return ["idle_sad", "sad_sit", "look_down"]
        case .sleepy:
            return ["idle_sleepy", "yawn", "sleepy_sit"]
        case .sick:
            return ["idle_sick", "sick_lie", "weak_movement"]
        case .playful:
            return ["idle_playful", "jump", "spin", "play_bow"]
        }
    }
    
    private func scheduleNextReminder() {
        // Schedule next care reminder based on puppy's current state
        let hoursUntilNextCare: Double
        
        switch puppyState.emotion {
        case .happy, .playful:
            hoursUntilNextCare = 4.0
        case .sad:
            hoursUntilNextCare = 2.0
        case .sick:
            hoursUntilNextCare = 1.0
        case .sleepy:
            hoursUntilNextCare = 6.0
        }
        
        notificationService.schedulePuppyCareReminder(
            after: hoursUntilNextCare,
            emotion: puppyState.emotion
        )
    }
}

// MARK: - Extensions

extension PuppyState {
    mutating func applyNaturalDecay() {
        let timeSinceUpdate = Date().timeIntervalSince(updatedAt)
        let hoursSinceUpdate = timeSinceUpdate / 3600.0
        
        // Natural decay rates per hour
        happiness = max(0.0, happiness - (hoursSinceUpdate * 2.0))
        energy = max(0.0, energy - (hoursSinceUpdate * 1.5))
        hunger = min(100.0, hunger + (hoursSinceUpdate * 3.0))
        health = max(0.0, health - (hoursSinceUpdate * 0.5))
        
        emotion = determineEmotion()
        updatedAt = Date()
    }
    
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
}