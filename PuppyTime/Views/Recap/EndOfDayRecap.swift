import SwiftUI

/// End-of-day recap with 3-panel storybook flipbook starring the puppy
struct EndOfDayRecap: View {
    let dayData: DayRecapData
    @State private var currentPage: Int = 0
    @State private var isAnimating = false
    @State private var showingRewards = false
    @Binding var isPresented: Bool
    
    private let totalPages = 3
    
    var body: some View {
        ZStack {
            // Storybook background
            storybookBackground
            
            VStack(spacing: 0) {
                // Storybook header
                storybookHeader
                
                // Main flipbook area
                flipbookArea
                
                // Navigation and controls
                navigationControls
            }
        }
        .onAppear {
            startRecapAnimation()
        }
    }
    
    // MARK: - Background
    
    private var storybookBackground: some View {
        ZStack {
            // Warm gradient background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.warmPastel(hue: 0.1, saturation: 0.3, brightness: 0.95),
                    Color.warmPastel(hue: 0.2, saturation: 0.2, brightness: 0.9)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Subtle texture overlay
            ForEach(0..<15, id: \.self) { _ in
                Circle()
                    .fill(Color.white.opacity(0.05))
                    .frame(width: CGFloat.random(in: 20...60))
                    .position(
                        x: CGFloat.random(in: 0...400),
                        y: CGFloat.random(in: 0...800)
                    )
            }
        }
    }
    
    // MARK: - Header
    
    private var storybookHeader: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: "book.closed.fill")
                    .foregroundColor(.brown)
                    .font(.title2)
                
                Text("Today's Puppy Story")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.brown)
                
                Spacer()
                
                Button(action: {
                    isPresented = false
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.gray)
                }
            }
            
            Text(formatDate(dayData.date))
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
    }
    
    // MARK: - Flipbook Area
    
    private var flipbookArea: some View {
        ZStack {
            // Book pages background
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .shadow(radius: 10)
                .padding(.horizontal, 20)
            
            // Page content
            TabView(selection: $currentPage) {
                // Page 1: Morning/Setup
                StorybookPage(
                    title: "Morning Adventure",
                    content: page1Content,
                    pageNumber: 1
                )
                .tag(0)
                
                // Page 2: Day Activity
                StorybookPage(
                    title: "Daily Journey",
                    content: page2Content,
                    pageNumber: 2
                )
                .tag(1)
                
                // Page 3: Evening/Results
                StorybookPage(
                    title: "Evening Rewards",
                    content: page3Content,
                    pageNumber: 3
                )
                .tag(2)
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
            .animation(.easeInOut(duration: 0.5), value: currentPage)
        }
        .frame(height: 500)
    }
    
    // MARK: - Page Contents
    
    private var page1Content: some View {
        VStack(spacing: 20) {
            // Morning puppy illustration
            ZStack {
                Circle()
                    .fill(Color.yellow.opacity(0.2))
                    .frame(width: 120, height: 120)
                
                EnhancedPuppyAnimationView(
                    emotion: .happy,
                    animationType: .tailWag,
                    tempo: .normal,
                    isPlaying: .constant(true)
                )
                .frame(width: 100, height: 100)
            }
            
            VStack(spacing: 12) {
                Text("Good morning! Your puppy woke up excited for a new day of digital wellness!")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.primary)
                
                // Morning stats
                HStack(spacing: 20) {
                    StatBadge(
                        icon: "sun.max.fill",
                        label: "Energy",
                        value: "\(Int(dayData.startingStats.energy))%",
                        color: .orange
                    )
                    
                    StatBadge(
                        icon: "heart.fill",
                        label: "Mood",
                        value: "\(Int(dayData.startingStats.happiness))%",
                        color: .red
                    )
                }
                
                Text("Daily Goal: \(formatTime(dayData.screenTimeGoal))")
                    .font(.caption)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(12)
                    .foregroundColor(.blue)
            }
        }
        .padding()
    }
    
    private var page2Content: some View {
        VStack(spacing: 20) {
            // Day activity illustration
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(getActivityBackgroundColor())
                    .frame(width: 140, height: 100)
                
                VStack(spacing: 8) {
                    EnhancedPuppyAnimationView(
                        emotion: dayData.dominantEmotion,
                        animationType: .playing,
                        tempo: dayData.overallPerformance == .excellent ? .victory : .normal,
                        isPlaying: .constant(true)
                    )
                    .frame(width: 80, height: 80)
                    
                    // Activity indicators
                    HStack(spacing: 4) {
                        ForEach(0..<min(dayData.interactionCount, 5), id: \.self) { _ in
                            Circle()
                                .fill(Color.green)
                                .frame(width: 6, height: 6)
                        }
                    }
                }
            }
            
            VStack(spacing: 12) {
                Text(getDayStoryText())
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.primary)
                
                // Screen time progress
                VStack(spacing: 8) {
                    HStack {
                        Text("Screen Time")
                            .font(.caption)
                            .fontWeight(.semibold)
                        
                        Spacer()
                        
                        Text("\(formatTime(dayData.actualScreenTime)) / \(formatTime(dayData.screenTimeGoal))")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    ProgressView(value: min(dayData.actualScreenTime / dayData.screenTimeGoal, 1.0))
                        .progressViewStyle(LinearProgressViewStyle(tint: getProgressColor()))
                        .scaleEffect(x: 1, y: 1.5)
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)
            }
        }
        .padding()
    }
    
    private var page3Content: some View {
        VStack(spacing: 20) {
            // Evening results illustration
            ZStack {
                Circle()
                    .fill(getResultBackgroundColor())
                    .frame(width: 120, height: 120)
                
                VStack {
                    EnhancedPuppyAnimationView(
                        emotion: dayData.endingStats.emotion,
                        animationType: dayData.overallPerformance == .excellent ? .reaction(.celebration) : .idle,
                        tempo: dayData.overallPerformance == .excellent ? .victory : .normal,
                        isPlaying: .constant(true)
                    )
                    .frame(width: 80, height: 80)
                    
                    // Performance indicator
                    Text(dayData.overallPerformance.emoji)
                        .font(.title)
                }
            }
            
            VStack(spacing: 12) {
                Text(getResultText())
                    .font(.body)
                    .fontWeight(.semibold)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.primary)
                
                // Rewards earned
                if dayData.rewardsEarned.kibble > 0 || dayData.rewardsEarned.chewToys > 0 {
                    VStack(spacing: 8) {
                        Text("Rewards Earned!")
                            .font(.headline)
                            .foregroundColor(.green)
                        
                        HStack(spacing: 20) {
                            if dayData.rewardsEarned.kibble > 0 {
                                RewardBadge(
                                    icon: "heart.fill",
                                    value: "\(dayData.rewardsEarned.kibble)",
                                    label: "Kibble",
                                    color: .orange
                                )
                            }
                            
                            if dayData.rewardsEarned.chewToys > 0 {
                                RewardBadge(
                                    icon: "gamecontroller.fill",
                                    value: "\(dayData.rewardsEarned.chewToys)",
                                    label: "Toys",
                                    color: .blue
                                )
                            }
                        }
                    }
                    .padding()
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(12)
                }
                
                // Streak information
                if dayData.streakCount > 0 {
                    HStack {
                        Image(systemName: "flame.fill")
                            .foregroundColor(.orange)
                        
                        Text("\(dayData.streakCount) day streak!")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.orange)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.orange.opacity(0.1))
                    .cornerRadius(8)
                }
            }
        }
        .padding()
    }
    
    // MARK: - Navigation Controls
    
    private var navigationControls: some View {
        VStack(spacing: 16) {
            // Page indicators
            HStack(spacing: 8) {
                ForEach(0..<totalPages, id: \.self) { index in
                    Circle()
                        .fill(index == currentPage ? Color.brown : Color.brown.opacity(0.3))
                        .frame(width: 8, height: 8)
                        .scaleEffect(index == currentPage ? 1.2 : 1.0)
                        .animation(.easeInOut(duration: 0.2), value: currentPage)
                }
            }
            
            // Navigation buttons
            HStack(spacing: 20) {
                Button(action: previousPage) {
                    HStack {
                        Image(systemName: "chevron.left")
                        Text("Previous")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(currentPage > 0 ? Color.brown : Color.gray)
                    .cornerRadius(25)
                }
                .disabled(currentPage == 0)
                
                Button(action: nextPage) {
                    HStack {
                        Text(currentPage == totalPages - 1 ? "Finish" : "Next")
                        if currentPage < totalPages - 1 {
                            Image(systemName: "chevron.right")
                        }
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Color.brown)
                    .cornerRadius(25)
                }
            }
        }
        .padding()
    }
    
    // MARK: - Helper Methods
    
    private func startRecapAnimation() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            withAnimation(.easeInOut(duration: 0.8)) {
                isAnimating = true
            }
        }
    }
    
    private func nextPage() {
        if currentPage < totalPages - 1 {
            withAnimation(.easeInOut(duration: 0.5)) {
                currentPage += 1
            }
        } else {
            // Finish the recap
            isPresented = false
        }
    }
    
    private func previousPage() {
        if currentPage > 0 {
            withAnimation(.easeInOut(duration: 0.5)) {
                currentPage -= 1
            }
        }
    }
    
    private func getActivityBackgroundColor() -> Color {
        switch dayData.overallPerformance {
        case .excellent: return Color.green.opacity(0.2)
        case .good: return Color.blue.opacity(0.2)
        case .fair: return Color.yellow.opacity(0.2)
        case .poor: return Color.red.opacity(0.2)
        }
    }
    
    private func getResultBackgroundColor() -> Color {
        switch dayData.overallPerformance {
        case .excellent: return Color.green.opacity(0.3)
        case .good: return Color.blue.opacity(0.3)
        case .fair: return Color.orange.opacity(0.3)
        case .poor: return Color.red.opacity(0.3)
        }
    }
    
    private func getProgressColor() -> Color {
        let ratio = dayData.actualScreenTime / dayData.screenTimeGoal
        if ratio <= 0.8 { return .green }
        else if ratio <= 1.0 { return .yellow }
        else { return .red }
    }
    
    private func getDayStoryText() -> String {
        switch dayData.overallPerformance {
        case .excellent:
            return "What an amazing day! Your puppy was thriving as you balanced screen time perfectly with real-world activities. Every interaction filled them with joy!"
        case .good:
            return "Your puppy had a great day! You managed your screen time well and gave them plenty of attention. They're proud of your progress!"
        case .fair:
            return "It was an okay day for your puppy. While there were some challenges with screen time, they appreciated the moments you spent together."
        case .poor:
            return "Your puppy had a tough day. Too much screen time left them feeling neglected, but they're hopeful tomorrow will be better!"
        }
    }
    
    private func getResultText() -> String {
        switch dayData.overallPerformance {
        case .excellent:
            return "Outstanding! Your puppy is incredibly happy and proud of your digital wellness journey!"
        case .good:
            return "Well done! Your puppy enjoyed a solid day of balanced screen time and attention."
        case .fair:
            return "Not bad! Your puppy sees room for improvement but appreciates your efforts."
        case .poor:
            return "Tomorrow is a new day! Your puppy believes you can do better and is ready to help."
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .full
        return formatter.string(from: date)
    }
    
    private func formatTime(_ seconds: TimeInterval) -> String {
        let hours = Int(seconds) / 3600
        let minutes = (Int(seconds) % 3600) / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

// MARK: - Supporting Views

struct StorybookPage: View {
    let title: String
    let content: AnyView
    let pageNumber: Int
    
    init(title: String, content: some View, pageNumber: Int) {
        self.title = title
        self.content = AnyView(content)
        self.pageNumber = pageNumber
    }
    
    var body: some View {
        VStack(spacing: 20) {
            // Page header
            HStack {
                Text(title)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.brown)
                
                Spacer()
                
                Text("Page \(pageNumber)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            // Page content
            content
            
            Spacer()
        }
        .padding()
    }
}

struct StatBadge: View {
    let icon: String
    let label: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
            
            Text(value)
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(color.opacity(0.1))
        .cornerRadius(8)
    }
}

struct RewardBadge: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption)
                    .foregroundColor(color)
                
                Text(value)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(color)
            }
            
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding(8)
        .background(color.opacity(0.1))
        .cornerRadius(6)
    }
}

// MARK: - Data Models

struct DayRecapData {
    let date: Date
    let startingStats: PuppyStats
    let endingStats: PuppyStats
    let screenTimeGoal: TimeInterval
    let actualScreenTime: TimeInterval
    let interactionCount: Int
    let dominantEmotion: PuppyEmotion
    let overallPerformance: DayPerformance
    let rewardsEarned: DayRewards
    let streakCount: Int
    let achievementsUnlocked: [Achievement]
}

struct PuppyStats {
    let emotion: PuppyEmotion
    let happiness: Double
    let energy: Double
    let health: Double
    let trust: Double
}

struct DayRewards {
    let kibble: Int
    let chewToys: Int
    let achievements: [Achievement]
}

enum DayPerformance {
    case excellent
    case good
    case fair
    case poor
    
    var emoji: String {
        switch self {
        case .excellent: return "🏆"
        case .good: return "⭐"
        case .fair: return "👍"
        case .poor: return "😔"
        }
    }
    
    var title: String {
        switch self {
        case .excellent: return "Excellent Day!"
        case .good: return "Good Day!"
        case .fair: return "Fair Day"
        case .poor: return "Challenging Day"
        }
    }
}

// MARK: - Preview

#Preview {
    EndOfDayRecap(
        dayData: DayRecapData(
            date: Date(),
            startingStats: PuppyStats(emotion: .happy, happiness: 80, energy: 90, health: 95, trust: 75),
            endingStats: PuppyStats(emotion: .playful, happiness: 90, energy: 70, health: 95, trust: 85),
            screenTimeGoal: 7200, // 2 hours
            actualScreenTime: 6300, // 1h 45m
            interactionCount: 5,
            dominantEmotion: .happy,
            overallPerformance: .excellent,
            rewardsEarned: DayRewards(kibble: 50, chewToys: 2, achievements: [.firstStreak]),
            streakCount: 3,
            achievementsUnlocked: [.firstStreak]
        ),
        isPresented: .constant(true)
    )
}