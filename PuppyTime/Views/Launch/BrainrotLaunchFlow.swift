import SwiftUI

/// Brainrot-style launch flow that mirrors the expressive animation quality
struct BrainrotLaunchFlow: View {
    @State private var currentStep: LaunchStep = .introduction
    @State private var puppyPosition: CGPoint = CGPoint(x: -100, y: 200)
    @State private var chewToys: [ChewToy] = []
    @State private var allowanceDisplayed = false
    @State private var isAnimating = false
    @State private var showingAllowanceText = false
    
    let screenTimeAllowance: TimeInterval
    let onLaunchComplete: () -> Void
    
    var body: some View {
        ZStack {
            // Dynamic background that shifts with launch progress
            launchBackground
            
            // Main launch content
            VStack {
                Spacer()
                
                // Puppy animation area
                puppyAnimationArea
                    .frame(height: 300)
                
                // Brain rot allowance display
                if showingAllowanceText {
                    allowanceDisplay
                        .transition(.scale.combined(with: .opacity))
                }
                
                Spacer()
                
                // Progress indicator
                if currentStep != .complete {
                    progressIndicator
                }
            }
            .padding()
        }
        .onAppear {
            startLaunchSequence()
        }
    }
    
    // MARK: - Background
    
    private var launchBackground: some View {
        ZStack {
            // Base gradient that evolves with launch progress
            LinearGradient(
                gradient: Gradient(colors: backgroundColors),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Floating particles for magical effect
            ForEach(0..<20, id: \.self) { index in
                Circle()
                    .fill(Color.white.opacity(0.1))
                    .frame(width: CGFloat.random(in: 5...15))
                    .position(
                        x: CGFloat.random(in: 0...400),
                        y: CGFloat.random(in: 0...800)
                    )
                    .scaleEffect(isAnimating ? 1.2 : 0.8)
                    .animation(
                        .easeInOut(duration: Double.random(in: 2...4))
                        .repeatForever(autoreverses: true),
                        value: isAnimating
                    )
            }
        }
    }
    
    private var backgroundColors: [Color] {
        switch currentStep {
        case .introduction:
            return [Color.purple.opacity(0.6), Color.blue.opacity(0.4)]
        case .puppyEntry:
            return [Color.blue.opacity(0.4), Color.green.opacity(0.3)]
        case .allowanceReveal:
            return [Color.green.opacity(0.3), Color.orange.opacity(0.4)]
        case .allowanceDistribution:
            return [Color.orange.opacity(0.4), Color.pink.opacity(0.3)]
        case .complete:
            return [Color.pink.opacity(0.3), Color.purple.opacity(0.2)]
        }
    }
    
    // MARK: - Puppy Animation Area
    
    private var puppyAnimationArea: some View {
        ZStack {
            // Puppy character
            EnhancedPuppyAnimationView(
                emotion: .playful,
                animationType: getCurrentAnimationType(),
                tempo: .excited,
                isPlaying: .constant(true)
            )
            .position(puppyPosition)
            .scaleEffect(getScaleForStep())
            
            // Chew toys scattered around
            ForEach(chewToys, id: \.id) { toy in
                ChewToyView(toy: toy)
                    .position(toy.position)
                    .scaleEffect(toy.scale)
                    .rotationEffect(.degrees(toy.rotation))
                    .opacity(toy.opacity)
            }
            
            // Magical sparkles when allowance is revealed
            if currentStep == .allowanceReveal {
                SparkleEffectView()
            }
        }
    }
    
    // MARK: - Allowance Display
    
    private var allowanceDisplay: some View {
        VStack(spacing: 16) {
            // Main allowance text
            VStack(spacing: 8) {
                Text("Your Brain Rot Allowance")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text("\(formatTime(screenTimeAllowance))")
                    .font(.largeTitle)
                    .fontWeight(.heavy)
                    .foregroundColor(.yellow)
                    .shadow(color: .orange, radius: 2)
            }
            
            // Chew toy counter
            HStack(spacing: 8) {
                Image(systemName: "heart.fill")
                    .foregroundColor(.red)
                
                Text("\(chewToys.count) Chew Toys Available")
                    .font(.headline)
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(Color.black.opacity(0.3))
            .cornerRadius(20)
        }
        .padding()
        .background(Color.black.opacity(0.4))
        .cornerRadius(16)
    }
    
    // MARK: - Progress Indicator
    
    private var progressIndicator: some View {
        HStack(spacing: 8) {
            ForEach(LaunchStep.allCases.indices, id: \.self) { index in
                Circle()
                    .fill(index <= currentStep.rawValue ? Color.white : Color.white.opacity(0.3))
                    .frame(width: 8, height: 8)
            }
        }
        .padding(.bottom, 40)
    }
    
    // MARK: - Launch Sequence
    
    private func startLaunchSequence() {
        isAnimating = true
        
        // Step 1: Introduction (0.5s)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            moveToStep(.puppyEntry)
        }
    }
    
    private func moveToStep(_ step: LaunchStep) {
        withAnimation(.easeInOut(duration: 0.5)) {
            currentStep = step
        }
        
        switch step {
        case .introduction:
            break
            
        case .puppyEntry:
            // Puppy trots in from left
            withAnimation(.easeOut(duration: 1.5)) {
                puppyPosition = CGPoint(x: 200, y: 200)
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                moveToStep(.allowanceReveal)
            }
            
        case .allowanceReveal:
            // Show allowance text and start generating chew toys
            withAnimation(.spring(response: 0.8, dampingFraction: 0.7)) {
                showingAllowanceText = true
            }
            
            generateChewToys()
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                moveToStep(.allowanceDistribution)
            }
            
        case .allowanceDistribution:
            // Animate chew toys scattering
            animateChewToyDistribution()
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                moveToStep(.complete)
            }
            
        case .complete:
            // Final celebration and transition
            celebrateCompletion()
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                onLaunchComplete()
            }
        }
    }
    
    // MARK: - Animation Helpers
    
    private func getCurrentAnimationType() -> PuppyAnimationType {
        switch currentStep {
        case .introduction:
            return .idle
        case .puppyEntry:
            return .happy
        case .allowanceReveal:
            return .reaction(.surprise)
        case .allowanceDistribution:
            return .trick(.spin)
        case .complete:
            return .reaction(.celebration)
        }
    }
    
    private func getScaleForStep() -> CGFloat {
        switch currentStep {
        case .introduction: return 0.5
        case .puppyEntry: return 1.0
        case .allowanceReveal: return 1.2
        case .allowanceDistribution: return 1.1
        case .complete: return 1.3
        }
    }
    
    private func generateChewToys() {
        let numberOfToys = min(max(Int(screenTimeAllowance / 900), 1), 8) // 1 toy per 15 minutes, max 8
        
        for i in 0..<numberOfToys {
            let toy = ChewToy(
                position: CGPoint(x: 200, y: 200), // Start at puppy position
                color: ChewToy.randomColor(),
                type: ChewToy.ToyType.allCases.randomElement() ?? .bone
            )
            
            chewToys.append(toy)
        }
    }
    
    private func animateChewToyDistribution() {
        for (index, _) in chewToys.enumerated() {
            let delay = Double(index) * 0.2
            
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
                    // Scatter toys in a circle around the puppy
                    let angle = Double(index) * (2 * .pi / Double(chewToys.count))
                    let radius: CGFloat = 80
                    
                    chewToys[index].position = CGPoint(
                        x: 200 + cos(angle) * radius,
                        y: 200 + sin(angle) * radius
                    )
                    chewToys[index].rotation = Double.random(in: 0...360)
                    chewToys[index].scale = 1.0
                }
            }
        }
    }
    
    private func celebrateCompletion() {
        // Puppy celebration animation
        withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
            puppyPosition.y -= 20 // Little jump
        }
        
        // Make chew toys bounce
        for index in chewToys.indices {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(index) * 0.1) {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.5)) {
                    chewToys[index].scale = 1.2
                    chewToys[index].opacity = 0.8
                }
            }
        }
    }
    
    // MARK: - Utility
    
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

struct ChewToyView: View {
    let toy: ChewToy
    @State private var isGlowing = false
    
    var body: some View {
        ZStack {
            // Toy shape
            Group {
                switch toy.type {
                case .bone:
                    BoneShape()
                        .fill(toy.color)
                        .frame(width: 30, height: 15)
                case .ball:
                    Circle()
                        .fill(toy.color)
                        .frame(width: 20, height: 20)
                case .rope:
                    Capsule()
                        .fill(toy.color)
                        .frame(width: 25, height: 8)
                case .stick:
                    RoundedRectangle(cornerRadius: 3)
                        .fill(toy.color)
                        .frame(width: 35, height: 6)
                }
            }
            .shadow(color: toy.color.opacity(0.5), radius: isGlowing ? 4 : 0)
            
            // Sparkle effect
            if isGlowing {
                ForEach(0..<3, id: \.self) { _ in
                    Image(systemName: "sparkle")
                        .foregroundColor(.yellow)
                        .font(.caption2)
                        .offset(
                            x: CGFloat.random(in: -15...15),
                            y: CGFloat.random(in: -15...15)
                        )
                        .opacity(0.8)
                }
            }
        }
        .onAppear {
            // Random glow animation
            DispatchQueue.main.asyncAfter(deadline: .now() + Double.random(in: 0...2)) {
                withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                    isGlowing.toggle()
                }
            }
        }
    }
}

struct BoneShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        // Simple bone shape
        let centerY = rect.midY
        let leftCircle = CGRect(x: rect.minX, y: centerY - 5, width: 10, height: 10)
        let rightCircle = CGRect(x: rect.maxX - 10, y: centerY - 5, width: 10, height: 10)
        let centerRect = CGRect(x: rect.minX + 5, y: centerY - 2, width: rect.width - 10, height: 4)
        
        path.addEllipse(in: leftCircle)
        path.addEllipse(in: rightCircle)
        path.addRect(centerRect)
        
        return path
    }
}

struct SparkleEffectView: View {
    @State private var sparkles: [Sparkle] = []
    
    var body: some View {
        ZStack {
            ForEach(sparkles, id: \.id) { sparkle in
                Image(systemName: "sparkle")
                    .foregroundColor(sparkle.color)
                    .font(.system(size: sparkle.size))
                    .position(sparkle.position)
                    .opacity(sparkle.opacity)
                    .scaleEffect(sparkle.scale)
            }
        }
        .onAppear {
            generateSparkles()
        }
    }
    
    private func generateSparkles() {
        for i in 0..<15 {
            let sparkle = Sparkle()
            sparkles.append(sparkle)
            
            // Animate each sparkle
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.1) {
                withAnimation(.easeOut(duration: 2.0)) {
                    if let index = sparkles.firstIndex(where: { $0.id == sparkle.id }) {
                        sparkles[index].position.y -= CGFloat.random(in: 50...100)
                        sparkles[index].opacity = 0.0
                        sparkles[index].scale = 2.0
                    }
                }
            }
        }
    }
}

// MARK: - Supporting Models

enum LaunchStep: Int, CaseIterable {
    case introduction = 0
    case puppyEntry = 1
    case allowanceReveal = 2
    case allowanceDistribution = 3
    case complete = 4
}

struct ChewToy {
    let id = UUID()
    var position: CGPoint
    var color: Color
    var type: ToyType
    var scale: CGFloat = 0.5
    var rotation: Double = 0.0
    var opacity: Double = 1.0
    
    enum ToyType: CaseIterable {
        case bone, ball, rope, stick
    }
    
    static func randomColor() -> Color {
        let colors: [Color] = [.red, .blue, .green, .orange, .purple, .yellow, .pink]
        return colors.randomElement() ?? .blue
    }
}

struct Sparkle {
    let id = UUID()
    var position: CGPoint = CGPoint(
        x: CGFloat.random(in: 150...250),
        y: CGFloat.random(in: 150...250)
    )
    var color: Color = [Color.yellow, Color.white, Color.orange].randomElement() ?? .yellow
    var size: CGFloat = CGFloat.random(in: 8...16)
    var opacity: Double = 1.0
    var scale: CGFloat = 1.0
}

// MARK: - Preview

#Preview {
    BrainrotLaunchFlow(
        screenTimeAllowance: 3600, // 1 hour
        onLaunchComplete: {
            print("Launch completed!")
        }
    )
}