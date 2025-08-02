import Foundation
import FamilyControls
import DeviceActivity

/// Represents screen time data and analytics
struct ScreenTimeData: Codable, Equatable {
    let id: UUID
    let date: Date
    let totalScreenTime: TimeInterval // in seconds
    let pickupCount: Int
    let firstPickup: Date?
    let lastPutDown: Date?
    let categoryBreakdown: [AppCategory: TimeInterval]
    let appUsage: [AppUsageData]
    
    /// Computed properties for analysis
    var weeklyAverage: Double {
        // This would be calculated from historical data
        // For now, return daily average in hours
        return totalScreenTime / 3600.0
    }
    
    var dailyGoalProgress: Double {
        let dailyGoal: TimeInterval = 2 * 3600 // 2 hours in seconds
        return min(1.0, totalScreenTime / dailyGoal)
    }
    
    var isWithinHealthyRange: Bool {
        let healthyLimit: TimeInterval = 2.5 * 3600 // 2.5 hours
        return totalScreenTime <= healthyLimit
    }
    
    var mostUsedCategory: AppCategory? {
        return categoryBreakdown.max(by: { $0.value < $1.value })?.key
    }
    
    var averageSessionLength: TimeInterval {
        guard pickupCount > 0 else { return 0 }
        return totalScreenTime / Double(pickupCount)
    }
    
    init(
        id: UUID = UUID(),
        date: Date = Date(),
        totalScreenTime: TimeInterval = 0,
        pickupCount: Int = 0,
        firstPickup: Date? = nil,
        lastPutDown: Date? = nil,
        categoryBreakdown: [AppCategory: TimeInterval] = [:],
        appUsage: [AppUsageData] = []
    ) {
        self.id = id
        self.date = date
        self.totalScreenTime = totalScreenTime
        self.pickupCount = pickupCount
        self.firstPickup = firstPickup
        self.lastPutDown = lastPutDown
        self.categoryBreakdown = categoryBreakdown
        self.appUsage = appUsage
    }
}

/// Individual app usage data
struct AppUsageData: Codable, Equatable, Identifiable {
    let id: UUID
    let bundleIdentifier: String
    let displayName: String
    let category: AppCategory
    let totalTime: TimeInterval
    let openCount: Int
    let lastUsed: Date?
    
    var formattedTime: String {
        let hours = Int(totalTime) / 3600
        let minutes = Int(totalTime % 3600) / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
    
    init(
        id: UUID = UUID(),
        bundleIdentifier: String,
        displayName: String,
        category: AppCategory,
        totalTime: TimeInterval,
        openCount: Int,
        lastUsed: Date? = nil
    ) {
        self.id = id
        self.bundleIdentifier = bundleIdentifier
        self.displayName = displayName
        self.category = category
        self.totalTime = totalTime
        self.openCount = openCount
        self.lastUsed = lastUsed
    }
}

/// App categories for organizing screen time data
enum AppCategory: String, CaseIterable, Codable {
    case social = "social"
    case entertainment = "entertainment"
    case productivity = "productivity"
    case games = "games"
    case education = "education"
    case health = "health"
    case news = "news"
    case shopping = "shopping"
    case travel = "travel"
    case utilities = "utilities"
    case other = "other"
    
    var displayName: String {
        switch self {
        case .social: return "Social"
        case .entertainment: return "Entertainment"
        case .productivity: return "Productivity"
        case .games: return "Games"
        case .education: return "Education"
        case .health: return "Health & Fitness"
        case .news: return "News"
        case .shopping: return "Shopping"
        case .travel: return "Travel"
        case .utilities: return "Utilities"
        case .other: return "Other"
        }
    }
    
    var iconName: String {
        switch self {
        case .social: return "person.3.fill"
        case .entertainment: return "tv.fill"
        case .productivity: return "briefcase.fill"
        case .games: return "gamecontroller.fill"
        case .education: return "book.fill"
        case .health: return "heart.fill"
        case .news: return "newspaper.fill"
        case .shopping: return "bag.fill"
        case .travel: return "airplane"
        case .utilities: return "wrench.fill"
        case .other: return "app.fill"
        }
    }
    
    var color: String {
        switch self {
        case .social: return "#E91E63"
        case .entertainment: return "#9C27B0"
        case .productivity: return "#2196F3"
        case .games: return "#FF9800"
        case .education: return "#4CAF50"
        case .health: return "#F44336"
        case .news: return "#607D8B"
        case .shopping: return "#FF5722"
        case .travel: return "#00BCD4"
        case .utilities: return "#795548"
        case .other: return "#9E9E9E"
        }
    }
    
    /// Determines if this category is considered "productive"
    var isProductive: Bool {
        switch self {
        case .productivity, .education, .health:
            return true
        default:
            return false
        }
    }
    
    /// Determines if this category might be considered "problematic" for excessive use
    var isDistractingWhenExcessive: Bool {
        switch self {
        case .social, .entertainment, .games:
            return true
        default:
            return false
        }
    }
}

/// Weekly screen time summary for trends and analytics
struct WeeklyScreenTimeData: Codable {
    let weekStartDate: Date
    let dailyData: [ScreenTimeData]
    let totalWeeklyTime: TimeInterval
    let averageDailyTime: TimeInterval
    let totalPickups: Int
    let weeklyTrend: ScreenTimeTrend
    
    var formattedWeeklyTime: String {
        let hours = Int(totalWeeklyTime) / 3600
        let minutes = Int(totalWeeklyTime % 3600) / 60
        return "\(hours)h \(minutes)m"
    }
    
    var formattedAverageTime: String {
        let hours = Int(averageDailyTime) / 3600
        let minutes = Int(averageDailyTime % 3600) / 60
        return "\(hours)h \(minutes)m"
    }
    
    init(weekStartDate: Date, dailyData: [ScreenTimeData]) {
        self.weekStartDate = weekStartDate
        self.dailyData = dailyData
        self.totalWeeklyTime = dailyData.reduce(0) { $0 + $1.totalScreenTime }
        self.averageDailyTime = dailyData.isEmpty ? 0 : totalWeeklyTime / Double(dailyData.count)
        self.totalPickups = dailyData.reduce(0) { $0 + $1.pickupCount }
        
        // Calculate trend (simplified)
        if dailyData.count >= 2 {
            let firstHalf = dailyData.prefix(dailyData.count / 2)
            let secondHalf = dailyData.suffix(dailyData.count / 2)
            
            let firstHalfAvg = firstHalf.reduce(0) { $0 + $1.totalScreenTime } / Double(firstHalf.count)
            let secondHalfAvg = secondHalf.reduce(0) { $0 + $1.totalScreenTime } / Double(secondHalf.count)
            
            if secondHalfAvg > firstHalfAvg * 1.1 {
                self.weeklyTrend = .increasing
            } else if secondHalfAvg < firstHalfAvg * 0.9 {
                self.weeklyTrend = .decreasing
            } else {
                self.weeklyTrend = .stable
            }
        } else {
            self.weeklyTrend = .stable
        }
    }
}

enum ScreenTimeTrend: String, Codable {
    case increasing = "increasing"
    case decreasing = "decreasing"
    case stable = "stable"
    
    var displayName: String {
        switch self {
        case .increasing: return "Increasing"
        case .decreasing: return "Decreasing"
        case .stable: return "Stable"
        }
    }
    
    var iconName: String {
        switch self {
        case .increasing: return "arrow.up.right"
        case .decreasing: return "arrow.down.right"
        case .stable: return "arrow.right"
        }
    }
    
    var color: String {
        switch self {
        case .increasing: return "#F44336"
        case .decreasing: return "#4CAF50"
        case .stable: return "#FF9800"
        }
    }
}