import Foundation
import FamilyControls
import DeviceActivity
import ManagedSettings
import Combine

/// Service responsible for managing screen time data collection and analysis
@MainActor
class ScreenTimeService: ObservableObject {
    static let shared = ScreenTimeService()
    
    @Published var isAuthorized = false
    @Published var currentScreenTimeData: ScreenTimeData?
    @Published var weeklyData: WeeklyScreenTimeData?
    @Published var isLoading = false
    @Published var error: ScreenTimeError?
    
    private let center = AuthorizationCenter.shared
    private let store = ManagedSettingsStore()
    private var cancellables = Set<AnyCancellable>()
    
    // Mock data for development
    private var useMockData: Bool {
        #if DEBUG
        return ProcessInfo.processInfo.environment["USE_MOCK_SCREEN_TIME"] == "true"
        #else
        return false
        #endif
    }
    
    private init() {
        setupSubscriptions()
    }
    
    deinit {
        cancellables.removeAll()
    }
    
    // MARK: - Authorization
    
    /// Request authorization for screen time access
    func requestAuthorization() async throws {
        guard !useMockData else {
            isAuthorized = true
            await loadMockData()
            return
        }
        
        isLoading = true
        error = nil
        
        do {
            try await center.requestAuthorization(for: .individual)
            isAuthorized = true
            await loadCurrentData()
        } catch {
            self.error = .authorizationFailed(error)
            isAuthorized = false
            throw error
        }
        
        isLoading = false
    }
    
    /// Check current authorization status
    func checkAuthorizationStatus() async {
        guard !useMockData else {
            isAuthorized = true
            return
        }
        
        switch center.authorizationStatus {
        case .approved:
            isAuthorized = true
            await loadCurrentData()
        case .denied, .notDetermined:
            isAuthorized = false
        @unknown default:
            isAuthorized = false
        }
    }
    
    // MARK: - Data Loading
    
    /// Load current day's screen time data
    func loadCurrentData() async {
        guard isAuthorized else { return }
        
        if useMockData {
            await loadMockData()
            return
        }
        
        isLoading = true
        error = nil
        
        do {
            let data = try await fetchTodayScreenTime()
            currentScreenTimeData = data
            
            // Also update weekly data
            await loadWeeklyData()
        } catch {
            self.error = .dataLoadFailed(error)
        }
        
        isLoading = false
    }
    
    /// Load weekly screen time data
    func loadWeeklyData() async {
        guard isAuthorized else { return }
        
        if useMockData {
            await loadMockWeeklyData()
            return
        }
        
        do {
            let calendar = Calendar.current
            let now = Date()
            let weekStart = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
            
            var dailyData: [ScreenTimeData] = []
            
            for i in 0..<7 {
                if let date = calendar.date(byAdding: .day, value: i, to: weekStart) {
                    let data = try await fetchScreenTimeForDate(date)
                    dailyData.append(data)
                }
            }
            
            weeklyData = WeeklyScreenTimeData(weekStartDate: weekStart, dailyData: dailyData)
        } catch {
            self.error = .dataLoadFailed(error)
        }
    }
    
    /// Refresh all screen time data
    func refreshData() async {
        await loadCurrentData()
    }
    
    // MARK: - Private Methods
    
    private func setupSubscriptions() {
        // Monitor authorization changes
        center.publisher(for: \.authorizationStatus)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] status in
                Task { @MainActor in
                    await self?.handleAuthorizationChange(status)
                }
            }
            .store(in: &cancellables)
    }
    
    private func handleAuthorizationChange(_ status: AuthorizationStatus) async {
        switch status {
        case .approved:
            isAuthorized = true
            await loadCurrentData()
        case .denied, .notDetermined:
            isAuthorized = false
            currentScreenTimeData = nil
            weeklyData = nil
        @unknown default:
            isAuthorized = false
        }
    }
    
    private func fetchTodayScreenTime() async throws -> ScreenTimeData {
        // In a real implementation, this would use DeviceActivityData
        // For now, return mock data
        return generateMockScreenTimeData(for: Date())
    }
    
    private func fetchScreenTimeForDate(_ date: Date) async throws -> ScreenTimeData {
        // In a real implementation, this would query historical data
        return generateMockScreenTimeData(for: date)
    }
    
    // MARK: - Mock Data Generation
    
    private func loadMockData() async {
        currentScreenTimeData = generateMockScreenTimeData(for: Date())
    }
    
    private func loadMockWeeklyData() async {
        let calendar = Calendar.current
        let now = Date()
        let weekStart = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
        
        var dailyData: [ScreenTimeData] = []
        
        for i in 0..<7 {
            if let date = calendar.date(byAdding: .day, value: i, to: weekStart) {
                let data = generateMockScreenTimeData(for: date)
                dailyData.append(data)
            }
        }
        
        weeklyData = WeeklyScreenTimeData(weekStartDate: weekStart, dailyData: dailyData)
    }
    
    private func generateMockScreenTimeData(for date: Date) -> ScreenTimeData {
        let calendar = Calendar.current
        let isToday = calendar.isDate(date, inSameDayAs: Date())
        let dayOfWeek = calendar.component(.weekday, from: date)
        
        // Generate realistic screen time based on day of week
        let baseScreenTime: TimeInterval
        if dayOfWeek == 1 || dayOfWeek == 7 { // Weekend
            baseScreenTime = TimeInterval.random(in: 2.5...5.0) * 3600 // 2.5-5 hours
        } else { // Weekday
            baseScreenTime = TimeInterval.random(in: 1.5...3.5) * 3600 // 1.5-3.5 hours
        }
        
        // Adjust for today (partial day)
        let screenTime = isToday ? baseScreenTime * 0.6 : baseScreenTime
        
        let pickupCount = Int.random(in: 30...80)
        
        // Generate category breakdown
        let categories: [AppCategory] = [.social, .entertainment, .productivity, .games, .news]
        var categoryBreakdown: [AppCategory: TimeInterval] = [:]
        var remainingTime = screenTime
        
        for (index, category) in categories.enumerated() {
            if index == categories.count - 1 {
                categoryBreakdown[category] = remainingTime
            } else {
                let categoryTime = remainingTime * Double.random(in: 0.1...0.4)
                categoryBreakdown[category] = categoryTime
                remainingTime -= categoryTime
            }
        }
        
        // Generate app usage data
        let appUsage = generateMockAppUsage(categoryBreakdown: categoryBreakdown, date: date)
        
        let firstPickup = isToday ? 
            calendar.date(byAdding: .hour, value: Int.random(in: 7...9), to: calendar.startOfDay(for: date)) :
            calendar.date(byAdding: .hour, value: Int.random(in: 7...10), to: calendar.startOfDay(for: date))
        
        let lastPutDown = isToday ?
            Date() :
            calendar.date(byAdding: .hour, value: Int.random(in: 21...23), to: calendar.startOfDay(for: date))
        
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
    
    private func generateMockAppUsage(categoryBreakdown: [AppCategory: TimeInterval], date: Date) -> [AppUsageData] {
        let mockApps: [AppCategory: [(String, String)]] = [
            .social: [
                ("com.instagram.app", "Instagram"),
                ("com.twitter.twitter", "Twitter"),
                ("com.facebook.Facebook", "Facebook"),
                ("com.snapchat.snapchat", "Snapchat")
            ],
            .entertainment: [
                ("com.netflix.Netflix", "Netflix"),
                ("com.youtube.ios", "YouTube"),
                ("com.spotify.client", "Spotify"),
                ("com.disney.disneyplus", "Disney+")
            ],
            .productivity: [
                ("com.microsoft.Office.Word", "Word"),
                ("com.apple.mail", "Mail"),
                ("com.slack.Slack", "Slack"),
                ("com.notion.NotionMobile", "Notion")
            ],
            .games: [
                ("com.supercell.clashofclans", "Clash of Clans"),
                ("com.king.candycrushsaga", "Candy Crush"),
                ("com.miHoYo.GenshinImpact", "Genshin Impact"),
                ("com.roblox.robloxmobile", "Roblox")
            ],
            .news: [
                ("com.apple.news", "Apple News"),
                ("com.cnn.iphone", "CNN"),
                ("com.reddit.Reddit", "Reddit"),
                ("com.medium.reader", "Medium")
            ]
        ]
        
        var appUsage: [AppUsageData] = []
        
        for (category, totalTime) in categoryBreakdown {
            guard let apps = mockApps[category], totalTime > 0 else { continue }
            
            let selectedApps = apps.shuffled().prefix(Int.random(in: 1...min(3, apps.count)))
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
                    openCount: Int.random(in: 1...15),
                    lastUsed: date
                )
                
                appUsage.append(usage)
                remainingTime -= appTime
            }
        }
        
        return appUsage.sorted { $0.totalTime > $1.totalTime }
    }
}

// MARK: - Error Types

enum ScreenTimeError: LocalizedError {
    case authorizationFailed(Error)
    case dataLoadFailed(Error)
    case unsupported
    case networkError
    
    var errorDescription: String? {
        switch self {
        case .authorizationFailed:
            return "Failed to get permission for Screen Time data"
        case .dataLoadFailed:
            return "Failed to load Screen Time data"
        case .unsupported:
            return "Screen Time monitoring is not supported on this device"
        case .networkError:
            return "Network error while loading Screen Time data"
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .authorizationFailed:
            return "Please go to Settings > Screen Time > Family Controls and enable access for PuppyTime"
        case .dataLoadFailed:
            return "Please try refreshing the data or restart the app"
        case .unsupported:
            return "This feature requires iOS 16.0 or later"
        case .networkError:
            return "Please check your internet connection and try again"
        }
    }
}

// MARK: - Extensions

extension ScreenTimeService {
    /// Get insights for the current screen time data
    func getScreenTimeInsights() -> ScreenTimeInsights? {
        guard let current = currentScreenTimeData,
              let weekly = weeklyData else { return nil }
        
        return ScreenTimeInsights(
            currentData: current,
            weeklyData: weekly,
            generatedAt: Date()
        )
    }
}

/// Screen time insights and analysis
struct ScreenTimeInsights {
    let currentData: ScreenTimeData
    let weeklyData: WeeklyScreenTimeData
    let generatedAt: Date
    
    var mostUsedApp: AppUsageData? {
        return currentData.appUsage.first
    }
    
    var screenTimeStatus: ScreenTimeStatus {
        if currentData.isWithinHealthyRange {
            return .healthy
        } else if currentData.totalScreenTime > 4 * 3600 { // 4 hours
            return .excessive
        } else {
            return .moderate
        }
    }
    
    var weeklyComparison: String {
        let previousWeekAvg = weeklyData.dailyData.prefix(3).reduce(0) { $0 + $1.totalScreenTime } / 3.0
        let recentDaysAvg = weeklyData.dailyData.suffix(3).reduce(0) { $0 + $1.totalScreenTime } / 3.0
        
        let percentChange = ((recentDaysAvg - previousWeekAvg) / previousWeekAvg) * 100
        
        if abs(percentChange) < 5 {
            return "Your screen time has remained stable this week"
        } else if percentChange > 0 {
            return "Your screen time has increased by \(Int(abs(percentChange)))% this week"
        } else {
            return "Your screen time has decreased by \(Int(abs(percentChange)))% this week"
        }
    }
    
    var recommendations: [String] {
        var recs: [String] = []
        
        switch screenTimeStatus {
        case .excessive:
            recs.append("Consider setting app limits for your most used apps")
            recs.append("Try implementing a digital sunset routine")
        case .moderate:
            recs.append("You're doing well! Try to maintain or slightly reduce usage")
        case .healthy:
            recs.append("Great job maintaining healthy screen time habits!")
        }
        
        if currentData.pickupCount > 100 {
            recs.append("Try reducing device pickups by batching notifications")
        }
        
        if let mostUsed = mostUsedApp, mostUsed.totalTime > 2 * 3600 {
            recs.append("Consider taking breaks from \(mostUsed.displayName)")
        }
        
        return recs
    }
}

enum ScreenTimeStatus {
    case healthy
    case moderate
    case excessive
    
    var displayName: String {
        switch self {
        case .healthy: return "Healthy"
        case .moderate: return "Moderate"
        case .excessive: return "Excessive"
        }
    }
    
    var color: String {
        switch self {
        case .healthy: return "#4CAF50"
        case .moderate: return "#FF9800"
        case .excessive: return "#F44336"
        }
    }
}