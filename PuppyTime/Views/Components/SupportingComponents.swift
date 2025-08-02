import SwiftUI

/// Screen time impact indicator for the stats section
struct ScreenTimeImpactIndicator: View {
    let impact: ScreenTimeImpact
    
    @State private var isAnimating = false
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: impact.icon)
                .font(.caption)
                .foregroundColor(impact.color)
                .scaleEffect(isAnimating ? 1.2 : 1.0)
                .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: isAnimating)
            
            Text(impact.shortText)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(impact.color)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(impact.color.opacity(0.2))
        .cornerRadius(8)
        .onAppear {
            isAnimating = true
        }
    }
}

/// Daily progress indicator for quick actions
struct DailyProgressIndicator: View {
    let used: TimeInterval
    let total: TimeInterval
    
    private var progress: Double {
        min(used / total, 1.0)
    }
    
    private var statusColor: Color {
        if progress <= 0.8 {
            return .green
        } else if progress <= 1.0 {
            return .orange
        } else {
            return .red
        }
    }
    
    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(statusColor)
                .frame(width: 8, height: 8)
            
            Text("\(Int(progress * 100))%")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(statusColor)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(statusColor.opacity(0.2))
        .cornerRadius(8)
    }
}

/// Mission completion indicator
struct MissionCompletionIndicator: View {
    let completed: Int
    let total: Int
    
    private var completionRate: Double {
        guard total > 0 else { return 0.0 }
        return Double(completed) / Double(total)
    }
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "checkmark.circle.fill")
                .font(.caption)
                .foregroundColor(.green)
            
            Text("\(completed)/\(total)")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.green)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color.green.opacity(0.2))
        .cornerRadius(8)
    }
}

// MARK: - ScreenTimeImpact Extensions

extension ScreenTimeImpact {
    var icon: String {
        switch self {
        case .positive: return "arrow.up.circle.fill"
        case .neutral: return "minus.circle.fill"
        case .negative: return "arrow.down.circle.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .positive: return .green
        case .neutral: return .blue
        case .negative: return .red
        }
    }
    
    var shortText: String {
        switch self {
        case .positive: return "Great!"
        case .neutral: return "OK"
        case .negative: return "Careful"
        }
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 20) {
        HStack {
            ScreenTimeImpactIndicator(impact: .positive)
            ScreenTimeImpactIndicator(impact: .neutral)
            ScreenTimeImpactIndicator(impact: .negative)
        }
        
        HStack {
            DailyProgressIndicator(used: 3600, total: 7200) // 50%
            DailyProgressIndicator(used: 6000, total: 7200) // 83%
            DailyProgressIndicator(used: 8000, total: 7200) // 111%
        }
        
        HStack {
            MissionCompletionIndicator(completed: 2, total: 5)
            MissionCompletionIndicator(completed: 5, total: 5)
            MissionCompletionIndicator(completed: 0, total: 3)
        }
    }
    .padding()
    .background(Color.black)
} 