import SwiftUI
import Combine

/// Real-time feedback system that provides immediate visual and haptic responses
struct RealTimeFeedbackSystem: View {
    @ObservedObject var feedbackManager: FeedbackManager
    @State private var activeKibbles: [FallingKibble] = []
    @State private var shatteredToys: [ShatteredToy] = []
    @State private var celebrationBurst: [CelebrationParticle] = []
    
    var body: some View {
        ZStack {
            // Falling kibbles when good behavior detected
            ForEach(activeKibbles, id: \.id) { kibble in
                KibbleView(kibble: kibble)
                    .position(kibble.position)
                    .opacity(kibble.opacity)
                    .scaleEffect(kibble.scale)
                    .rotationEffect(.degrees(kibble.rotation))
            }
            
            // Shattered toy fragments when limits exceeded
            ForEach(shatteredToys, id: \.id) { toy in
                ShatteredToyView(toy: toy)
                    .position(toy.position)
                    .opacity(toy.opacity)
                    .scaleEffect(toy.scale)
                    .rotationEffect(.degrees(toy.rotation))
            }
            
            // Celebration burst for achievements
            ForEach(celebrationBurst, id: \.id) { particle in
                CelebrationParticleView(particle: particle)
                    .position(particle.position)
                    .opacity(particle.opacity)
                    .scaleEffect(particle.scale)
            }
        }
        .onReceive(feedbackManager.$currentEvent) { event in
            handleFeedbackEvent(event)
        }
    }
    
    // MARK: - Event Handling
    
    private func handleFeedbackEvent(_ event: FeedbackEvent?) {
        guard let event = event else { return }
        
        switch event.type {
        case .kibbleDrop:
            triggerKibbleDrop(amount: event.intensity)
        case .toyShatter:
            triggerToyShatter(severity: event.intensity)
        case .celebration:
            triggerCelebrationBurst(intensity: event.intensity)
        case .disappointment:
            triggerDisappointmentEffect()
        case .streakReward:
            triggerStreakReward()
        }
        
        // Trigger haptic feedback
        HapticManager.shared.provideFeedback(for: event.type, intensity: event.intensity)
    }
    
    // MARK: - Kibble Drop Animation
    
    private func triggerKibbleDrop(amount: Int) {
        let kibbleCount = min(max(amount, 1), 10) // 1-10 kibbles
        
        for i in 0..<kibbleCount {
            let kibble = FallingKibble(
                startPosition: CGPoint(
                    x: CGFloat.random(in: 100...300),
                    y: -20
                ),
                color: KibbleColor.allCases.randomElement() ?? .brown
            )
            
            activeKibbles.append(kibble)
            
            // Animate kibble falling with delay for cascade effect
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.1) {
                animateKibbleFall(kibble: kibble)
            }
        }
    }
    
    private func animateKibbleFall(kibble: FallingKibble) {
        guard let index = activeKibbles.firstIndex(where: { $0.id == kibble.id }) else { return }
        
        // Physics-based fall animation
        withAnimation(.easeIn(duration: 1.5)) {
            activeKibbles[index].position.y += 400
            activeKibbles[index].position.x += CGFloat.random(in: -30...30) // Wind effect
            activeKibbles[index].rotation += 720 // Two full rotations
        }
        
        // Bounce effect when hitting ground
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                if index < activeKibbles.count {
                    activeKibbles[index].scale = 1.2
                    activeKibbles[index].position.y -= 20
                }
            }
            
            // Fade out
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.easeOut(duration: 0.5)) {
                    if index < activeKibbles.count {
                        activeKibbles[index].opacity = 0.0
                        activeKibbles[index].scale = 0.5
                    }
                }
                
                // Remove from array
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    activeKibbles.removeAll { $0.id == kibble.id }
                }
            }
        }
    }
    
    // MARK: - Toy Shatter Animation
    
    private func triggerToyShatter(severity: Int) {
        let fragmentCount = min(max(severity * 3, 5), 15) // 5-15 fragments
        let centerPoint = CGPoint(x: 200, y: 250) // Center of screen
        
        for i in 0..<fragmentCount {
            let fragment = ShatteredToy(
                startPosition: centerPoint,
                fragmentType: ShatteredToy.FragmentType.allCases.randomElement() ?? .triangle,
                color: [Color.red, Color.blue, Color.green, Color.yellow].randomElement() ?? .gray
            )
            
            shatteredToys.append(fragment)
            
            // Animate fragments exploding outward
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.05) {
                animateToyFragment(fragment: fragment, index: i, total: fragmentCount)
            }
        }
    }
    
    private func animateToyFragment(fragment: ShatteredToy, index: Int, total: Int) {
        guard let arrayIndex = shatteredToys.firstIndex(where: { $0.id == fragment.id }) else { return }
        
        // Calculate explosion direction
        let angle = (Double(index) / Double(total)) * 2 * .pi
        let distance = CGFloat.random(in: 80...150)
        
        withAnimation(.easeOut(duration: 1.0)) {
            shatteredToys[arrayIndex].position.x += cos(angle) * distance
            shatteredToys[arrayIndex].position.y += sin(angle) * distance
            shatteredToys[arrayIndex].rotation += Double.random(in: 360...720)
            shatteredToys[arrayIndex].scale = CGFloat.random(in: 0.3...0.8)
        }
        
        // Fade out
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            withAnimation(.easeOut(duration: 1.0)) {
                if arrayIndex < shatteredToys.count {
                    shatteredToys[arrayIndex].opacity = 0.0
                }
            }
            
            // Remove from array
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                shatteredToys.removeAll { $0.id == fragment.id }
            }
        }
    }
    
    // MARK: - Celebration Burst
    
    private func triggerCelebrationBurst(intensity: Int) {
        let particleCount = min(max(intensity * 5, 10), 30) // 10-30 particles
        let centerPoint = CGPoint(x: 200, y: 200)
        
        for i in 0..<particleCount {
            let particle = CelebrationParticle(
                startPosition: centerPoint,
                color: CelebrationParticle.celebrationColors.randomElement() ?? .yellow,
                type: CelebrationParticle.ParticleType.allCases.randomElement() ?? .star
            )
            
            celebrationBurst.append(particle)
            
            // Animate particles bursting outward
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.02) {
                animateCelebrationParticle(particle: particle, index: i, total: particleCount)
            }
        }
    }
    
    private func animateCelebrationParticle(particle: CelebrationParticle, index: Int, total: Int) {
        guard let arrayIndex = celebrationBurst.firstIndex(where: { $0.id == particle.id }) else { return }
        
        // Calculate burst direction
        let angle = (Double(index) / Double(total)) * 2 * .pi
        let distance = CGFloat.random(in: 60...120)
        
        withAnimation(.spring(response: 1.0, dampingFraction: 0.7)) {
            celebrationBurst[arrayIndex].position.x += cos(angle) * distance
            celebrationBurst[arrayIndex].position.y += sin(angle) * distance
            celebrationBurst[arrayIndex].scale = 1.5
        }
        
        // Fade out with delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            withAnimation(.easeOut(duration: 1.0)) {
                if arrayIndex < celebrationBurst.count {
                    celebrationBurst[arrayIndex].opacity = 0.0
                    celebrationBurst[arrayIndex].scale = 0.5
                }
            }
            
            // Remove from array
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                celebrationBurst.removeAll { $0.id == particle.id }
            }
        }
    }
    
    // MARK: - Other Effects
    
    private func triggerDisappointmentEffect() {
        // Create a subtle gray overlay that fades in and out
        // This could be implemented as a separate overlay view
    }
    
    private func triggerStreakReward() {
        // Special rainbow burst for streak achievements
        triggerCelebrationBurst(intensity: 6)
        
        // Add rainbow trail effect
        let rainbowColors: [Color] = [.red, .orange, .yellow, .green, .blue, .purple]
        
        for (index, color) in rainbowColors.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(index) * 0.1) {
                let particle = CelebrationParticle(
                    startPosition: CGPoint(x: 200, y: 150),
                    color: color,
                    type: .heart
                )
                celebrationBurst.append(particle)
                animateCelebrationParticle(particle: particle, index: index, total: rainbowColors.count)
            }
        }
    }
}

// MARK: - Supporting Views

struct KibbleView: View {
    let kibble: FallingKibble
    
    var body: some View {
        ZStack {
            // Kibble shape
            RoundedRectangle(cornerRadius: 3)
                .fill(kibble.color.color)
                .frame(width: 8, height: 12)
            
            // Shine effect
            RoundedRectangle(cornerRadius: 2)
                .fill(Color.white.opacity(0.3))
                .frame(width: 3, height: 6)
                .offset(x: -1, y: -2)
        }
        .shadow(color: kibble.color.color.opacity(0.5), radius: 2)
    }
}

struct ShatteredToyView: View {
    let toy: ShatteredToy
    
    var body: some View {
        Group {
            switch toy.fragmentType {
            case .triangle:
                Triangle()
                    .fill(toy.color)
                    .frame(width: 12, height: 12)
            case .square:
                Rectangle()
                    .fill(toy.color)
                    .frame(width: 10, height: 10)
            case .circle:
                Circle()
                    .fill(toy.color)
                    .frame(width: 8, height: 8)
            case .diamond:
                Diamond()
                    .fill(toy.color)
                    .frame(width: 10, height: 10)
            }
        }
        .shadow(color: .black.opacity(0.3), radius: 1)
    }
}

struct CelebrationParticleView: View {
    let particle: CelebrationParticle
    
    var body: some View {
        Group {
            switch particle.type {
            case .star:
                Image(systemName: "star.fill")
                    .foregroundColor(particle.color)
                    .font(.system(size: 14))
            case .heart:
                Image(systemName: "heart.fill")
                    .foregroundColor(particle.color)
                    .font(.system(size: 12))
            case .sparkle:
                Image(systemName: "sparkle")
                    .foregroundColor(particle.color)
                    .font(.system(size: 10))
            case .circle:
                Circle()
                    .fill(particle.color)
                    .frame(width: 8, height: 8)
            }
        }
        .shadow(color: particle.color.opacity(0.5), radius: 2)
    }
}

// MARK: - Custom Shapes

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

struct Diamond: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        path.closeSubpath()
        return path
    }
}

// MARK: - Data Models

struct FallingKibble {
    let id = UUID()
    var position: CGPoint
    var color: KibbleColor
    var opacity: Double = 1.0
    var scale: CGFloat = 1.0
    var rotation: Double = 0.0
    
    init(startPosition: CGPoint, color: KibbleColor) {
        self.position = startPosition
        self.color = color
    }
}

enum KibbleColor: CaseIterable {
    case brown, salmon, chicken, beef, vegetable
    
    var color: Color {
        switch self {
        case .brown: return .brown
        case .salmon: return .pink
        case .chicken: return .yellow
        case .beef: return .red.opacity(0.8)
        case .vegetable: return .green
        }
    }
}

struct ShatteredToy {
    let id = UUID()
    var position: CGPoint
    var fragmentType: FragmentType
    var color: Color
    var opacity: Double = 1.0
    var scale: CGFloat = 1.0
    var rotation: Double = 0.0
    
    enum FragmentType: CaseIterable {
        case triangle, square, circle, diamond
    }
    
    init(startPosition: CGPoint, fragmentType: FragmentType, color: Color) {
        self.position = startPosition
        self.fragmentType = fragmentType
        self.color = color
    }
}

struct CelebrationParticle {
    let id = UUID()
    var position: CGPoint
    var color: Color
    var type: ParticleType
    var opacity: Double = 1.0
    var scale: CGFloat = 1.0
    
    enum ParticleType: CaseIterable {
        case star, heart, sparkle, circle
    }
    
    static let celebrationColors: [Color] = [
        .yellow, .orange, .pink, .purple, .blue, .green, .red
    ]
    
    init(startPosition: CGPoint, color: Color, type: ParticleType) {
        self.position = startPosition
        self.color = color
        self.type = type
    }
}

// MARK: - Feedback Manager

class FeedbackManager: ObservableObject {
    @Published var currentEvent: FeedbackEvent?
    
    private var eventQueue: [FeedbackEvent] = []
    private var isProcessingEvents = false
    
    func triggerEvent(_ type: FeedbackEventType, intensity: Int = 1) {
        let event = FeedbackEvent(type: type, intensity: intensity)
        eventQueue.append(event)
        processNextEvent()
    }
    
    private func processNextEvent() {
        guard !isProcessingEvents, !eventQueue.isEmpty else { return }
        
        isProcessingEvents = true
        let event = eventQueue.removeFirst()
        
        DispatchQueue.main.async {
            self.currentEvent = event
        }
        
        // Clear event after animation duration
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.currentEvent = nil
            self.isProcessingEvents = false
            self.processNextEvent() // Process next event in queue
        }
    }
}

struct FeedbackEvent {
    let id = UUID()
    let type: FeedbackEventType
    let intensity: Int
    let timestamp = Date()
}

enum FeedbackEventType {
    case kibbleDrop
    case toyShatter
    case celebration
    case disappointment
    case streakReward
}

// MARK: - Haptic Manager

class HapticManager {
    static let shared = HapticManager()
    
    private init() {}
    
    func provideFeedback(for eventType: FeedbackEventType, intensity: Int) {
        let impactGenerator = UIImpactFeedbackGenerator()
        
        switch eventType {
        case .kibbleDrop:
            // Gentle tap for kibble
            impactGenerator.impactOccurred(intensity: 0.3)
        case .toyShatter:
            // Strong vibration for shattering
            impactGenerator.impactOccurred(intensity: 1.0)
        case .celebration:
            // Multiple gentle taps
            for i in 0..<intensity {
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.1) {
                    impactGenerator.impactOccurred(intensity: 0.5)
                }
            }
        case .disappointment:
            // Single heavy thud
            impactGenerator.impactOccurred(intensity: 0.8)
        case .streakReward:
            // Special celebration pattern
            let pattern = [0.0, 0.1, 0.2, 0.4, 0.6]
            for (index, delay) in pattern.enumerated() {
                DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                    impactGenerator.impactOccurred(intensity: CGFloat(index) * 0.2 + 0.2)
                }
            }
        }
    }
}

// MARK: - Preview

#Preview {
    RealTimeFeedbackSystem(feedbackManager: FeedbackManager())
        .frame(height: 400)
}