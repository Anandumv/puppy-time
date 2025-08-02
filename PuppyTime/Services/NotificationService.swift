import Foundation
import UserNotifications
import UIKit

/// Service for managing local notifications and reminders
@MainActor
class NotificationService: ObservableObject {
    static let shared = NotificationService()
    
    @Published var isAuthorized = false
    @Published var settings: UNNotificationSettings?
    
    private let center = UNUserNotificationCenter.current()
    
    private init() {
        center.delegate = self
        Task {
            await checkAuthorizationStatus()
        }
    }
    
    // MARK: - Authorization
    
    /// Request notification permissions
    func requestAuthorization() async throws {
        let options: UNAuthorizationOptions = [.alert, .sound, .badge, .provisional]
        
        do {
            let granted = try await center.requestAuthorization(options: options)
            isAuthorized = granted
            
            if granted {
                await getNotificationSettings()
            }
        } catch {
            throw NotificationError.authorizationFailed(error)
        }
    }
    
    /// Check current authorization status
    func checkAuthorizationStatus() async {
        await getNotificationSettings()
        isAuthorized = settings?.authorizationStatus == .authorized || 
                      settings?.authorizationStatus == .provisional
    }
    
    private func getNotificationSettings() async {
        settings = await center.notificationSettings()
    }
    
    // MARK: - Puppy Care Notifications
    
    /// Schedule puppy care reminder
    func schedulePuppyCareReminder(after hours: Double, emotion: PuppyEmotion) {
        guard isAuthorized else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "Your Puppy Needs Attention! 🐕"
        content.body = getPuppyCareMessage(for: emotion)
        content.sound = UNNotificationSound.default
        content.badge = 1
        
        // Add custom data
        content.userInfo = [
            "type": "puppy_care",
            "emotion": emotion.rawValue,
            "timestamp": Date().timeIntervalSince1970
        ]
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: hours * 3600, repeats: false)
        let request = UNNotificationRequest(
            identifier: "puppy_care_\(emotion.rawValue)",
            content: content,
            trigger: trigger
        )
        
        center.add(request) { error in
            if let error = error {
                print("Error scheduling puppy care notification: \(error)")
            }
        }
    }
    
    /// Schedule screen time reminder
    func scheduleScreenTimeReminder(frequency: ReminderFrequency) {
        guard isAuthorized, frequency != .off else { return }
        
        // Cancel existing reminders
        center.removePendingNotificationRequests(withIdentifiers: ["screen_time_reminder"])
        
        let content = UNMutableNotificationContent()
        content.title = "Screen Time Check-in 📱"
        content.body = "How's your screen time looking today? Check on your puppy!"
        content.sound = UNNotificationSound.default
        content.badge = 1
        
        content.userInfo = [
            "type": "screen_time_reminder",
            "frequency": frequency.rawValue,
            "timestamp": Date().timeIntervalSince1970
        ]
        
        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: Double(frequency.intervalMinutes * 60),
            repeats: true
        )
        
        let request = UNNotificationRequest(
            identifier: "screen_time_reminder",
            content: content,
            trigger: trigger
        )
        
        center.add(request) { error in
            if let error = error {
                print("Error scheduling screen time reminder: \(error)")
            }
        }
    }
    
    /// Schedule daily check-in reminder
    func scheduleDailyCheckIn() {
        guard isAuthorized else { return }
        
        // Cancel existing daily reminder
        center.removePendingNotificationRequests(withIdentifiers: ["daily_checkin"])
        
        let content = UNMutableNotificationContent()
        content.title = "Daily Check-in Time! 🌟"
        content.body = "Visit your puppy and earn your daily Kibble!"
        content.sound = UNNotificationSound.default
        content.badge = 1
        
        content.userInfo = [
            "type": "daily_checkin",
            "timestamp": Date().timeIntervalSince1970
        ]
        
        // Schedule for 9 AM every day
        var dateComponents = DateComponents()
        dateComponents.hour = 9
        dateComponents.minute = 0
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(
            identifier: "daily_checkin",
            content: content,
            trigger: trigger
        )
        
        center.add(request) { error in
            if let error = error {
                print("Error scheduling daily check-in: \(error)")
            }
        }
    }
    
    /// Schedule mission completion celebration
    func scheduleMissionCelebration(mission: Mission, kibbleEarned: Int) {
        guard isAuthorized else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "Mission Completed! 🎉"
        content.body = "You completed '\(mission.title)' and earned \(kibbleEarned) Kibble!"
        content.sound = UNNotificationSound.default
        content.badge = 1
        
        content.userInfo = [
            "type": "mission_complete",
            "mission_id": mission.id.uuidString,
            "kibble_earned": kibbleEarned,
            "timestamp": Date().timeIntervalSince1970
        ]
        
        // Show immediately
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(
            identifier: "mission_complete_\(mission.id.uuidString)",
            content: content,
            trigger: trigger
        )
        
        center.add(request) { error in
            if let error = error {
                print("Error scheduling mission celebration: \(error)")
            }
        }
    }
    
    /// Schedule streak milestone notification
    func scheduleStreakMilestone(days: Int, kibbleBonus: Int) {
        guard isAuthorized else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "Streak Milestone! 🔥"
        content.body = "Amazing! You've maintained a \(days)-day streak and earned \(kibbleBonus) bonus Kibble!"
        content.sound = UNNotificationSound.default
        content.badge = 1
        
        content.userInfo = [
            "type": "streak_milestone",
            "days": days,
            "kibble_bonus": kibbleBonus,
            "timestamp": Date().timeIntervalSince1970
        ]
        
        // Show immediately
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(
            identifier: "streak_milestone_\(days)",
            content: content,
            trigger: trigger
        )
        
        center.add(request) { error in
            if let error = error {
                print("Error scheduling streak milestone: \(error)")
            }
        }
    }
    
    /// Schedule achievement unlock notification
    func scheduleAchievementUnlock(achievement: Achievement) {
        guard isAuthorized else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "Achievement Unlocked! 🏆"
        content.body = "\(achievement.displayName): \(achievement.description)"
        content.sound = UNNotificationSound.default
        content.badge = 1
        
        content.userInfo = [
            "type": "achievement_unlock",
            "achievement": achievement.rawValue,
            "kibble_reward": achievement.kibbleReward,
            "timestamp": Date().timeIntervalSince1970
        ]
        
        // Show immediately
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(
            identifier: "achievement_\(achievement.rawValue)",
            content: content,
            trigger: trigger
        )
        
        center.add(request) { error in
            if let error = error {
                print("Error scheduling achievement notification: \(error)")
            }
        }
    }
    
    // MARK: - Quiet Hours
    
    /// Schedule quiet hours (disable notifications during specific times)
    func updateQuietHours(_ quietHours: QuietHours?) {
        // This would integrate with Focus modes on iOS 15+
        // For now, we'll implement a simple check in the delegate
    }
    
    // MARK: - Notification Management
    
    /// Cancel all pending notifications
    func cancelAllNotifications() {
        center.removeAllPendingNotificationRequests()
        center.removeAllDeliveredNotifications()
    }
    
    /// Cancel specific notification type
    func cancelNotifications(of type: NotificationType) {
        let identifiers = getIdentifiersForType(type)
        center.removePendingNotificationRequests(withIdentifiers: identifiers)
    }
    
    /// Get pending notifications count
    func getPendingNotificationsCount() async -> Int {
        let requests = await center.pendingNotificationRequests()
        return requests.count
    }
    
    /// Clear badge count
    func clearBadge() {
        UIApplication.shared.applicationIconBadgeNumber = 0
    }
    
    // MARK: - Private Helpers
    
    private func getPuppyCareMessage(for emotion: PuppyEmotion) -> String {
        switch emotion {
        case .sad:
            return "Your puppy is feeling sad and needs some attention. Maybe it's time to play or feed them?"
        case .sick:
            return "Your puppy isn't feeling well. Check their health and consider reducing screen time."
        case .sleepy:
            return "Your puppy is getting tired. Time to let them rest and take a break from screens."
        case .hungry:
            return "Your puppy is hungry! Feed them some treats to boost their happiness."
        case .playful:
            return "Your puppy is full of energy and wants to play! Interact with them now."
        case .happy:
            return "Your puppy is happy! Keep up the great work with your screen time habits."
        }
    }
    
    private func getIdentifiersForType(_ type: NotificationType) -> [String] {
        switch type {
        case .puppyCare:
            return PuppyEmotion.allCases.map { "puppy_care_\($0.rawValue)" }
        case .screenTimeReminder:
            return ["screen_time_reminder"]
        case .dailyCheckIn:
            return ["daily_checkin"]
        case .missionComplete:
            return [] // Would need to track these separately
        case .streakMilestone:
            return [] // Would need to track these separately
        case .achievementUnlock:
            return Achievement.allCases.map { "achievement_\($0.rawValue)" }
        }
    }
}

// MARK: - UNUserNotificationCenterDelegate

extension NotificationService: UNUserNotificationCenterDelegate {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        // Check quiet hours
        if let profile = try? await LocalDataManager.shared.loadUserProfile(),
           let quietHours = profile.preferences.quietHours,
           quietHours.isInQuietHours() {
            // Don't show notification during quiet hours
            completionHandler([])
            return
        }
        
        // Show notification with banner, sound, and badge
        completionHandler([.banner, .sound, .badge])
    }
    
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let userInfo = response.notification.request.content.userInfo
        
        // Handle notification tap based on type
        if let type = userInfo["type"] as? String {
            handleNotificationResponse(type: type, userInfo: userInfo)
        }
        
        completionHandler()
    }
    
    private func handleNotificationResponse(type: String, userInfo: [AnyHashable: Any]) {
        switch type {
        case "puppy_care":
            // Navigate to home screen to interact with puppy
            NotificationCenter.default.post(name: .navigateToHome, object: nil)
            
        case "screen_time_reminder":
            // Navigate to profile screen to check screen time
            NotificationCenter.default.post(name: .navigateToProfile, object: nil)
            
        case "daily_checkin":
            // Navigate to home screen for daily check-in
            NotificationCenter.default.post(name: .navigateToHome, object: nil)
            
        case "mission_complete":
            // Navigate to rewards screen to see completed mission
            NotificationCenter.default.post(name: .navigateToRewards, object: nil)
            
        case "streak_milestone", "achievement_unlock":
            // Navigate to profile screen to see achievements
            NotificationCenter.default.post(name: .navigateToProfile, object: nil)
            
        default:
            break
        }
    }
}

// MARK: - Supporting Types

enum NotificationType {
    case puppyCare
    case screenTimeReminder
    case dailyCheckIn
    case missionComplete
    case streakMilestone
    case achievementUnlock
}

enum NotificationError: LocalizedError {
    case authorizationFailed(Error)
    case schedulingFailed(Error)
    case unsupported
    
    var errorDescription: String? {
        switch self {
        case .authorizationFailed:
            return "Failed to get notification permissions"
        case .schedulingFailed:
            return "Failed to schedule notification"
        case .unsupported:
            return "Notifications are not supported on this device"
        }
    }
}

// MARK: - Notification Names

extension Notification.Name {
    static let navigateToHome = Notification.Name("navigateToHome")
    static let navigateToRewards = Notification.Name("navigateToRewards")
    static let navigateToProfile = Notification.Name("navigateToProfile")
}