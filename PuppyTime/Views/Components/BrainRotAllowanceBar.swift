import SwiftUI

/// Brain rot allowance bar that visualizes screen time as chew toys
struct BrainRotAllowanceBar: View {
    let used: TimeInterval
    let total: TimeInterval
    let chewToys: Int
    
    @State private var isAnimating = false
    @State private var showingTooltip = false
    @State private var tooltipText = ""
    
    private var usagePercentage: Double {
        min(used / total, 1.0)
    }
    
    private var allowanceStatus: AllowanceStatus {
        if usagePercentage <= 0.8 {
            return .withinLimits
        } else if usagePercentage <= 1.0 {
            return .approaching
        } else {
            return .exceeded
        }
    }
    
    var body: some View {
        VStack(spacing: 12) {
            // Header with allowance info
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Brain Rot Allowance")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                    
                    Text("\(formatTime(used)) / \(formatTime(total))")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                }
                
                Spacer()
                
                // Status indicator
                AllowanceStatusBadge(status: allowanceStatus)
            }
            
            // Chew toy visualization
            chewToyVisualization
            
            // Progress bar
            progressBar
            
            // Tooltip
            if showingTooltip {
                tooltipView
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .padding()
        .background(Color.black.opacity(0.3))
        .cornerRadius(16)
        .onAppear {
            startAnimation()
        }
    }
    
    // MARK: - Chew Toy Visualization
    
    private var chewToyVisualization: some View {
        VStack(spacing: 8) {
            Text("Available Chew Toys")
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))
            
            HStack(spacing: 8) {
                ForEach(0..<max(chewToys, 1), id: \.self) { index in
                    ChewToyIndicator(
                        isAvailable: index < chewToys,
                        isAnimating: isAnimating,
                        delay: Double(index) * 0.1
                    )
                    .onTapGesture {
                        showTooltip(for: index)
                    }
                }
            }
        }
    }
    
    // MARK: - Progress Bar
    
    private var progressBar: some View {
        VStack(spacing: 4) {
            // Main progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Background
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.white.opacity(0.2))
                        .frame(height: 12)
                    
                    // Progress fill
                    RoundedRectangle(cornerRadius: 8)
                        .fill(progressGradient)
                        .frame(width: geometry.size.width * usagePercentage, height: 12)
                        .animation(.easeInOut(duration: 1.0), value: usagePercentage)
                    
                    // Threshold markers
                    HStack {
                        Spacer()
                            .frame(width: geometry.size.width * 0.8)
                        
                        Rectangle()
                            .fill(Color.orange.opacity(0.6))
                            .frame(width: 2, height: 12)
                        
                        Spacer()
                            .frame(width: geometry.size.width * 0.2 - 2)
                    }
                }
            }
            .frame(height: 12)
            
            // Threshold labels
            HStack {
                Spacer()
                    .frame(width: 0)
                
                Spacer()
                    .frame(width: UIScreen.main.bounds.width * 0.8 - 40)
                
                Text("80%")
                    .font(.caption2)
                    .foregroundColor(.orange)
                
                Spacer()
            }
        }
    }
    
    // MARK: - Tooltip
    
    private var tooltipView: some View {
        Text(tooltipText)
            .font(.caption)
            .foregroundColor(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.black.opacity(0.8))
            .cornerRadius(8)
            .onTapGesture {
                hideTooltip()
            }
    }
    
    // MARK: - Helper Methods
    
    private var progressGradient: LinearGradient {
        switch allowanceStatus {
        case .withinLimits:
            return LinearGradient(
                colors: [.green, .green.opacity(0.7)],
                startPoint: .leading,
                endPoint: .trailing
            )
        case .approaching:
            return LinearGradient(
                colors: [.green, .orange],
                startPoint: .leading,
                endPoint: .trailing
            )
        case .exceeded:
            return LinearGradient(
                colors: [.orange, .red],
                startPoint: .leading,
                endPoint: .trailing
            )
        }
    }
    
    private func startAnimation() {
        withAnimation(.easeInOut(duration: 0.5)) {
            isAnimating = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            withAnimation(.easeInOut(duration: 0.5)) {
                isAnimating = false
            }
        }
    }
    
    private func showTooltip(for index: Int) {
        let remainingToys = chewToys - index
        tooltipText = "\(remainingToys) chew toy\(remainingToys == 1 ? "" : "s") remaining"
        
        withAnimation(.easeInOut(duration: 0.2)) {
            showingTooltip = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            hideTooltip()
        }
    }
    
    private func hideTooltip() {
        withAnimation(.easeInOut(duration: 0.2)) {
            showingTooltip = false
        }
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

struct ChewToyIndicator: View {
    let isAvailable: Bool
    let isAnimating: Bool
    let delay: Double
    
    @State private var isGlowing = false
    @State private var isBouncing = false
    
    var body: some View {
        ZStack {
            // Chew toy shape
            Group {
                if isAvailable {
                    // Available chew toy
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.orange)
                        .frame(width: 20, height: 12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(Color.white, lineWidth: 1)
                        )
                        .scaleEffect(isBouncing ? 1.1 : 1.0)
                        .shadow(color: isGlowing ? .orange : .clear, radius: 4)
                } else {
                    // Used chew toy
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.gray.opacity(0.5))
                        .frame(width: 20, height: 12)
                        .overlay(
                            Image(systemName: "xmark")
                                .font(.caption2)
                                .foregroundColor(.white)
                        )
                }
            }
        }
        .onAppear {
            if isAvailable {
                startGlowAnimation()
                startBounceAnimation()
            }
        }
    }
    
    private func startGlowAnimation() {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                isGlowing = true
            }
        }
    }
    
    private func startBounceAnimation() {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay + 0.5) {
            withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) {
                isBouncing = true
            }
        }
    }
}

struct AllowanceStatusBadge: View {
    let status: AllowanceStatus
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: status.icon)
                .font(.caption)
                .foregroundColor(status.color)
            
            Text(status.text)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(status.color)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(status.color.opacity(0.2))
        .cornerRadius(8)
    }
}

// MARK: - Supporting Enums

enum AllowanceStatus {
    case withinLimits
    case approaching
    case exceeded
    
    var icon: String {
        switch self {
        case .withinLimits: return "checkmark.circle.fill"
        case .approaching: return "exclamationmark.triangle.fill"
        case .exceeded: return "xmark.circle.fill"
        }
    }
    
    var text: String {
        switch self {
        case .withinLimits: return "Good"
        case .approaching: return "Careful"
        case .exceeded: return "Over"
        }
    }
    
    var color: Color {
        switch self {
        case .withinLimits: return .green
        case .approaching: return .orange
        case .exceeded: return .red
        }
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 20) {
        BrainRotAllowanceBar(
            used: 3600, // 1 hour
            total: 7200, // 2 hours
            chewToys: 4
        )
        
        BrainRotAllowanceBar(
            used: 6000, // 1h 40m
            total: 7200, // 2 hours
            chewToys: 1
        )
        
        BrainRotAllowanceBar(
            used: 8000, // 2h 13m
            total: 7200, // 2 hours
            chewToys: 0
        )
    }
    .padding()
    .background(Color.black)
} 