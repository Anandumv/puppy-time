import SwiftUI
import Lottie

/// Enhanced puppy animation view with fluid, expressive animations tied to screen-time habits
struct EnhancedPuppyAnimationView: View {
    let emotion: PuppyEmotion
    let animationType: PuppyAnimationType
    let tempo: AnimationTempo
    @Binding var isPlaying: Bool
    
    // Animation states for smooth transitions
    @State private var currentAnimationName: String = ""
    @State private var animationSpeed: CGFloat = 1.0
    @State private var shouldLoop: Bool = true
    @State private var transitionProgress: CGFloat = 0.0
    @State private var previousEmotion: PuppyEmotion?
    @State private var microExpressionTimer: Timer?
    @State private var currentMicroExpression: MicroExpression = .neutral
    
    // Screen time integration
    @State private var screenTimePulse: CGFloat = 1.0
    @State private var allowanceIndicator: AllowanceIndicator = .normal
    
    var body: some View {
        ZStack {
            // Main puppy animation with enhanced transitions
            LottieAnimationView(
                animationName: currentAnimationName,
                loopMode: shouldLoop ? .loop : .playOnce,
                speed: animationSpeed,
                isPlaying: $isPlaying
            )
            .scaleEffect(screenTimePulse)
            .overlay(
                // Micro-expressions overlay
                MicroExpressionOverlay(expression: currentMicroExpression)
                    .opacity(transitionProgress > 0.8 ? 0.0 : 1.0)
            )
            
            // Screen time allowance indicator
            if allowanceIndicator != .normal {
                AllowanceIndicatorView(indicator: allowanceIndicator)
                    .position(x: 50, y: -30)
            }
            
            // Transition overlay for smooth emotion changes
            if transitionProgress > 0.0 && transitionProgress < 1.0 {
                TransitionOverlay(
                    fromEmotion: previousEmotion ?? emotion,
                    toEmotion: emotion,
                    progress: transitionProgress
                )
            }
        }
        .onAppear {
            updateAnimation()
            startMicroExpressionCycle()
            startScreenTimePulse()
        }
        .onChange(of: emotion) { oldEmotion, newEmotion in
            if oldEmotion != newEmotion {
                triggerEmotionTransition(from: oldEmotion, to: newEmotion)
            }
        }
        .onChange(of: animationType) { _, _ in
            updateAnimation()
        }
        .onChange(of: tempo) { _, _ in
            updateAnimationSpeed()
        }
        .onDisappear {
            microExpressionTimer?.invalidate()
        }
    }
    
    // MARK: - Animation Management
    
    private func updateAnimation() {
        let newAnimationName = getAnimationName()
        if newAnimationName != currentAnimationName {
            currentAnimationName = newAnimationName
        }
        updateAnimationSpeed()
        updateLoopMode()
    }
    
    private func getAnimationName() -> String {
        switch animationType {
        case .idle:
            return "puppy_idle_\(emotion.rawValue)"
        case .happy:
            return "puppy_happy_\(emotion.rawValue)"
        case .eating:
            return "puppy_eating_\(emotion.rawValue)"
        case .playing:
            return "puppy_playing_\(emotion.rawValue)"
        case .sleeping:
            return "puppy_sleeping_\(emotion.rawValue)"
        case .tailWag:
            return "puppy_tail_wag_\(emotion.rawValue)"
        case .transition(let fromEmotion, let toEmotion):
            return "puppy_transition_\(fromEmotion.rawValue)_to_\(toEmotion.rawValue)"
        case .trick(let trickType):
            return "puppy_trick_\(trickType.rawValue)"
        case .reaction(let reactionType):
            return "puppy_reaction_\(reactionType.rawValue)"
        }
    }
    
    private func updateAnimationSpeed() {
        switch tempo {
        case .idle:
            animationSpeed = 0.5 // 1 Hz equivalent (slow breathing)
        case .normal:
            animationSpeed = 1.0
        case .victory:
            animationSpeed = 1.5 // 2 Hz equivalent
        case .negative:
            animationSpeed = 0.25 // Half-speed for sadness
        case .excited:
            animationSpeed = 2.0
        }
    }
    
    private func updateLoopMode() {
        switch animationType {
        case .idle, .sleeping, .tailWag:
            shouldLoop = true
        case .transition, .trick, .reaction:
            shouldLoop = false
        case .eating, .playing, .happy:
            shouldLoop = true
        }
    }
    
    // MARK: - Emotion Transitions
    
    private func triggerEmotionTransition(from oldEmotion: PuppyEmotion, to newEmotion: PuppyEmotion) {
        previousEmotion = oldEmotion
        
        withAnimation(.easeInOut(duration: 0.8)) {
            transitionProgress = 1.0
        }
        
        // Update animation after transition
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            updateAnimation()
        }
        
        // Complete transition
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            withAnimation(.easeInOut(duration: 0.2)) {
                transitionProgress = 0.0
            }
            previousEmotion = nil
        }
    }
    
    // MARK: - Micro-Expressions
    
    private func startMicroExpressionCycle() {
        microExpressionTimer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: true) { _ in
            triggerRandomMicroExpression()
        }
    }
    
    private func triggerRandomMicroExpression() {
        let expressions: [MicroExpression] = [.blink, .headTilt, .earWiggle, .noseWrinkle]
        let randomExpression = expressions.randomElement() ?? .blink
        
        withAnimation(.easeInOut(duration: 0.3)) {
            currentMicroExpression = randomExpression
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation(.easeInOut(duration: 0.3)) {
                currentMicroExpression = .neutral
            }
        }
    }
    
    // MARK: - Screen Time Integration
    
    private func startScreenTimePulse() {
        // Pulse based on screen time usage
        Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { _ in
            withAnimation(.easeInOut(duration: 1.0)) {
                screenTimePulse = 1.05
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                withAnimation(.easeInOut(duration: 1.0)) {
                    screenTimePulse = 1.0
                }
            }
        }
    }
    
    func updateAllowanceIndicator(_ indicator: AllowanceIndicator) {
        withAnimation(.easeInOut(duration: 0.5)) {
            allowanceIndicator = indicator
        }
    }
}

// MARK: - Supporting Views

struct MicroExpressionOverlay: View {
    let expression: MicroExpression
    
    var body: some View {
        Group {
            switch expression {
            case .neutral:
                EmptyView()
            case .blink:
                BlinkEffect()
            case .headTilt:
                HeadTiltEffect()
            case .earWiggle:
                EarWiggleEffect()
            case .noseWrinkle:
                NoseWrinkleEffect()
            }
        }
    }
}

struct BlinkEffect: View {
    @State private var isBlinking = false
    
    var body: some View {
        Rectangle()
            .fill(Color.black.opacity(0.3))
            .frame(height: 2)
            .scaleEffect(x: isBlinking ? 1.0 : 0.0, anchor: .center)
            .animation(.easeInOut(duration: 0.1), value: isBlinking)
            .onAppear {
                isBlinking = true
            }
    }
}

struct HeadTiltEffect: View {
    @State private var isTilting = false
    
    var body: some View {
        Rectangle()
            .fill(Color.blue.opacity(0.2))
            .frame(width: 2, height: 20)
            .rotationEffect(.degrees(isTilting ? 15 : 0))
            .animation(.easeInOut(duration: 0.3), value: isTilting)
            .onAppear {
                isTilting = true
            }
    }
}

struct EarWiggleEffect: View {
    @State private var isWiggling = false
    
    var body: some View {
        HStack(spacing: 20) {
            Circle()
                .fill(Color.pink.opacity(0.3))
                .frame(width: 8, height: 8)
                .scaleEffect(isWiggling ? 1.2 : 1.0)
            
            Circle()
                .fill(Color.pink.opacity(0.3))
                .frame(width: 8, height: 8)
                .scaleEffect(isWiggling ? 1.0 : 1.2)
        }
        .animation(.easeInOut(duration: 0.2).repeatCount(3), value: isWiggling)
        .onAppear {
            isWiggling = true
        }
    }
}

struct NoseWrinkleEffect: View {
    @State private var isWrinkling = false
    
    var body: some View {
        Circle()
            .fill(Color.brown.opacity(0.4))
            .frame(width: 6, height: 6)
            .scaleEffect(isWrinkling ? 1.3 : 1.0)
            .animation(.easeInOut(duration: 0.2).repeatCount(2), value: isWrinkling)
            .onAppear {
                isWrinkling = true
            }
    }
}

struct TransitionOverlay: View {
    let fromEmotion: PuppyEmotion
    let toEmotion: PuppyEmotion
    let progress: CGFloat
    
    var body: some View {
        ZStack {
            // Emotion color transition
            Circle()
                .fill(Color.emotionColor(for: fromEmotion).opacity(0.3 * (1 - progress)))
                .frame(width: 200, height: 200)
            
            Circle()
                .fill(Color.emotionColor(for: toEmotion).opacity(0.3 * progress))
                .frame(width: 200, height: 200)
        }
        .scaleEffect(1.0 + progress * 0.1)
    }
}

struct AllowanceIndicatorView: View {
    let indicator: AllowanceIndicator
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: indicator.icon)
                .font(.caption)
                .foregroundColor(indicator.color)
            
            Text(indicator.text)
                .font(.caption2)
                .foregroundColor(indicator.color)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(indicator.color.opacity(0.2))
        .cornerRadius(8)
    }
}

// MARK: - Supporting Enums

enum MicroExpression {
    case neutral
    case blink
    case headTilt
    case earWiggle
    case noseWrinkle
}

enum AllowanceIndicator {
    case normal
    case approaching
    case exceeded
    case excellent
    
    var icon: String {
        switch self {
        case .normal: return "circle"
        case .approaching: return "exclamationmark.triangle"
        case .exceeded: return "xmark.circle"
        case .excellent: return "checkmark.circle"
        }
    }
    
    var text: String {
        switch self {
        case .normal: return "OK"
        case .approaching: return "Careful"
        case .exceeded: return "Over"
        case .excellent: return "Great"
        }
    }
    
    var color: Color {
        switch self {
        case .normal: return .blue
        case .approaching: return .orange
        case .exceeded: return .red
        case .excellent: return .green
        }
    }
}

// MARK: - Color Extensions

extension Color {
    static func emotionColor(for emotion: PuppyEmotion) -> Color {
        switch emotion {
        case .happy: return .green
        case .sad: return .blue
        case .sleepy: return .purple
        case .sick: return .red
        case .playful: return .orange
        }
    }
}

// MARK: - Preview

#Preview {
    EnhancedPuppyAnimationView(
        emotion: .happy,
        animationType: .idle,
        tempo: .normal,
        isPlaying: .constant(true)
    )
    .frame(width: 200, height: 200)
} 